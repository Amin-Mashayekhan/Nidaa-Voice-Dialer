import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';
import 'package:web/web.dart' as web;

/// The browser: contacts from a .vcf file the person opens (kept in the
/// page's memory only), the browser's speech service when it has one, and
/// numbers handed over as "tel:" links. Settings live in localStorage.
PlatformServices buildWebServices() => PlatformServices(
  capabilities: PlatformCapabilities.browser,
  speech: WebSpeechEngine(),
  permissions: const _BrowserPermissions(),
  addressBook: null,
  filePicker: WebFilePicker(),
  sims: const _NoSims(),
  calls: const WebTelLinks(),
  documents: const LocalStorageDocuments(),
  platformLabel: 'web',
);

// ------------------------------------------------------------------ speech

/// The Web Speech API (`SpeechRecognition`, `webkitSpeechRecognition` in
/// Chrome and Safari). The browser asks for the microphone itself.
class WebSpeechEngine implements SpeechEngine {
  JSObject? _active;

  static JSFunction? get _constructor {
    final g = globalContext;
    for (final name in ['SpeechRecognition', 'webkitSpeechRecognition']) {
      if (g.has(name)) return g[name] as JSFunction?;
    }
    return null;
  }

  @override
  Future<SpeechAvailability> availability(String languageTag) async =>
      _constructor == null
      ? SpeechAvailability.unavailable
      : SpeechAvailability.available;

  @override
  Stream<SpeechEvent> listen(String languageTag) {
    final out = StreamController<SpeechEvent>();
    final ctor = _constructor;
    if (ctor == null) {
      out.add(const SpeechFailed(ListenFailure.unavailable));
      unawaited(out.close());
      return out.stream;
    }
    // One session at a time: a session that was left running is stopped
    // (its stream then ends without an answer).
    final previous = _active;
    if (previous != null) _abort(previous);
    final r = ctor.callAsConstructor<JSObject>();
    _active = r;
    var ended = false;
    // The one place a session ends: with a last event, or with none (the
    // listener reads a stream that just ends as silence).
    void end([SpeechEvent? last]) {
      if (ended) return;
      ended = true;
      if (identical(_active, r)) _active = null;
      if (last != null) out.add(last);
      unawaited(out.close());
    }

    r
      ..['lang'] = languageTag.toJS
      ..['interimResults'] = true.toJS
      ..['continuous'] = false.toJS
      ..['maxAlternatives'] = 5.toJS
      ..['onstart'] = ((JSObject _) {
        if (!ended) out.add(const SpeechStarted());
      }).toJS
      ..['onresult'] = ((JSObject event) {
        final results = event['results']! as JSObject;
        final count = (results['length']! as JSNumber).toDartInt;
        if (count == 0) return;
        final last = results.callMethod<JSObject>(
          'item'.toJS,
          (count - 1).toJS,
        );
        final isFinal = (last['isFinal'] as JSBoolean?)?.toDart ?? false;
        final n = (last['length']! as JSNumber).toDartInt;
        final texts = [
          for (var i = 0; i < n; i++)
            (last.callMethod<JSObject>('item'.toJS, i.toJS)['transcript']
                        as JSString?)
                    ?.toDart ??
                '',
        ].where((t) => t.trim().isNotEmpty).toList();
        if (isFinal) {
          end(SpeechFinal(texts));
        } else if (texts.isNotEmpty && !ended) {
          out.add(SpeechPartial(texts.first));
        }
      }).toJS
      ..['onerror'] = ((JSObject event) {
        final code = (event['error'] as JSString?)?.toDart;
        // "aborted" follows a cancel (ours, or the browser's when the page
        // loses the microphone): the session just ends.
        if (code == 'aborted') return end();
        end(SpeechFailed(_failure(code)));
      }).toJS
      // Ended without a result: the stream's end counts as silence.
      ..['onend'] = ((JSObject _) => end()).toJS;
    try {
      r.callMethod<JSAny?>('start'.toJS);
    } on Object {
      end(const SpeechFailed(ListenFailure.busy));
    }
    out.onCancel = () {
      if (!ended) {
        ended = true;
        _abort(r);
      }
    };
    return out.stream;
  }

  static ListenFailure _failure(String? code) => switch (code) {
    'no-speech' => ListenFailure.noSpeech,
    'not-allowed' || 'service-not-allowed' => ListenFailure.noPermission,
    'audio-capture' => ListenFailure.noPermission,
    'network' => ListenFailure.network,
    'language-not-supported' => ListenFailure.languageUnsupported,
    _ => ListenFailure.internal,
  };

  void _abort(JSObject r) {
    try {
      r.callMethod<JSAny?>('abort'.toJS);
    } on Object {
      // Already stopped.
    }
    if (identical(_active, r)) _active = null;
  }

  @override
  Future<void> cancel() async {
    final r = _active;
    if (r != null) _abort(r);
  }
}

// ------------------------------------------------------------ other bits

class _BrowserPermissions implements PermissionGate {
  const _BrowserPermissions();

  @override
  Future<PermissionState> status(AppPermission permission) async =>
      PermissionState.granted;

  @override
  Future<PermissionState> request(AppPermission permission) async =>
      PermissionState.granted;

  @override
  Future<void> openAppSettings() async {}
}

class _NoSims implements SimDirectory {
  const _NoSims();

  @override
  Future<SimLookup> sims() async => const SimsUnknown();
}

/// Opens "tel:" links; the system (or a phone paired with it) takes over.
class WebTelLinks implements CallPlacer {
  const WebTelLinks();

  @override
  Future<CallOutcome> placeCall(String number, {String? simId}) async =>
      await openDialer(number) ? CallOutcome.placed : CallOutcome.failed;

  @override
  Future<bool> openDialer(String number) async {
    final dialable = latinDigits(number).replaceAll(RegExp('[^0-9+*#,;]'), '');
    if (dialable.isEmpty) return false;
    (web.document.createElement('a') as web.HTMLAnchorElement)
      ..href = 'tel:${dialable.replaceAll('#', '%23')}'
      ..click();
    // A page cannot tell whether anything handled the link.
    return true;
  }

  @override
  Future<Set<String>> emergencyAmong(List<String> numbers) async => const {};
}

/// The browser's file chooser. The file is read into memory; the page
/// cannot open it again later, so nothing is remembered.
class WebFilePicker implements ContactsFilePicker {
  /// Ends the chooser that is still open, as "cancelled".
  void Function()? _closeOpenChooser;

  @override
  Future<PickedFile?> pick() {
    // A browser that does not report "cancel" leaves the earlier call
    // waiting for ever; asking again ends it.
    _closeOpenChooser?.call();

    final done = Completer<PickedFile?>();
    // In the page, but not shown: some browsers (Safari on phones) report
    // nothing for a file field that is not part of the page.
    final input = web.document.createElement('input') as web.HTMLInputElement
      ..type = 'file'
      ..accept = '.vcf,.vcard,text/vcard,text/x-vcard'
      ..style.display = 'none';
    late final JSFunction onChange;
    late final JSFunction onCancel;
    late final void Function() close;
    // The one place a chooser ends: its listeners and its element go.
    void finish({PickedFile? file, Object? error}) {
      if (done.isCompleted) return;
      input
        ..removeEventListener('change', onChange)
        ..removeEventListener('cancel', onCancel)
        ..remove();
      if (identical(_closeOpenChooser, close)) _closeOpenChooser = null;
      if (error == null) {
        done.complete(file);
      } else {
        done.completeError(error);
      }
    }

    close = finish;
    onChange = ((web.Event _) {
      final file = input.files?.item(0);
      if (file == null) return finish();
      unawaited(
        _read(file).then(
          (picked) => finish(file: picked),
          onError: (Object e) => finish(error: e),
        ),
      );
    }).toJS;
    onCancel = ((web.Event _) => finish()).toJS;
    _closeOpenChooser = close;
    web.document.body?.append(input);
    input
      ..addEventListener('change', onChange)
      ..addEventListener('cancel', onCancel)
      ..click();
    return done.future;
  }

  /// A UTF-8 byte-order mark, which is not part of the text.
  static const int _byteOrderMarkBytes = 3;

  static Future<PickedFile> _read(web.File file) async {
    // Past the limit only the start is read: enough for the caller to see
    // that the text is longer than a contacts file may be, also after the
    // byte-order mark is taken off.
    const most = maxContactsFileBytes + _byteOrderMarkBytes + 1;
    final blob = file.size > most ? file.slice(0, most) : file;
    var text = (await blob.text().toDart).toDart;
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    return PickedFile(text: text, name: file.name);
  }

  @override
  Future<String?> read(String path) async => null;
}

/// Settings in the browser's localStorage, under "nidaa.".
class LocalStorageDocuments implements DocumentStore {
  const LocalStorageDocuments();

  static String _key(String name) => 'nidaa.$name';

  @override
  Future<String?> read(String name) async =>
      web.window.localStorage.getItem(_key(name));

  @override
  Future<void> write(String name, String text) async =>
      web.window.localStorage.setItem(_key(name), text);

  @override
  Future<void> setAside(String name) async {
    final storage = web.window.localStorage;
    final text = storage.getItem(_key(name));
    if (text == null) return;
    storage
      ..setItem('${_key(name)}.damaged', text)
      ..removeItem(_key(name));
  }
}
