import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';
import 'package:flutter/services.dart';

const MethodChannel _native = MethodChannel('voice_dialer/native');
const EventChannel _contactsEvents = EventChannel('voice_dialer/contacts');
const EventChannel _speechEvents = EventChannel('voice_dialer/speech');

/// The Android services, over the channels that `MainActivity.kt` serves.
Future<PlatformServices> buildAndroidServices(DocumentStore documents) async {
  final caps =
      await _native.invokeMapMethod<String, Object?>('capabilities') ??
      const {};
  final hasTelephony = caps['hasTelephony'] == true;
  final capabilities = PlatformCapabilities(
    readsAddressBook: true,
    opensContactsFile: false,
    remembersContactsFile: false,
    canCallDirectly: caps['canCallDirectly'] == true,
    choosesSim: caps['choosesSim'] == true,
    hasTelephony: hasTelephony,
    hasPermissions: true,
    speechKind: SpeechKind.device,
  );
  return PlatformServices(
    capabilities: capabilities,
    speech: AndroidSpeechEngine(),
    permissions: AndroidPermissionGate(),
    addressBook: AndroidAddressBook(),
    filePicker: null,
    sims: AndroidSimDirectory(),
    calls: AndroidCallPlacer(),
    documents: documents,
    platformLabel: 'android ${caps['sdk'] ?? '?'}',
  );
}

class AndroidSpeechEngine implements SpeechEngine {
  /// One stream for the whole run; each session listens to it while it
  /// lasts.
  final Stream<Object?> _events = _speechEvents.receiveBroadcastStream();

  @override
  Future<SpeechAvailability> availability(String languageTag) async {
    final answer = await _native.invokeMethod<String>(
      'speechAvailability',
      languageTag,
    );
    return switch (answer) {
      'available' => SpeechAvailability.available,
      'languageUnsupported' => SpeechAvailability.languageUnsupported,
      _ => SpeechAvailability.unavailable,
    };
  }

  @override
  Stream<SpeechEvent> listen(String languageTag) {
    late final StreamController<SpeechEvent> out;
    StreamSubscription<Object?>? sub;
    void finish() {
      unawaited(sub?.cancel());
      sub = null;
      unawaited(out.close());
    }

    out = StreamController<SpeechEvent>(
      onListen: () {
        sub = _events.listen(
          (raw) {
            final event = _speechEvent(raw);
            if (event == null || out.isClosed) return;
            out.add(event);
            if (event is SpeechFinal || event is SpeechFailed) finish();
          },
          onError: (Object _) {
            if (!out.isClosed) {
              out.add(const SpeechFailed(ListenFailure.internal));
            }
            finish();
          },
        );
        unawaited(
          _native.invokeMethod<void>('startListening', languageTag).catchError((
            Object _,
          ) {
            if (!out.isClosed) {
              out.add(const SpeechFailed(ListenFailure.unavailable));
            }
            finish();
          }),
        );
      },
      onCancel: () async {
        await sub?.cancel();
        sub = null;
      },
    );
    return out.stream;
  }

  @override
  Future<void> cancel() => _native.invokeMethod<void>('cancelListening');
}

SpeechEvent? _speechEvent(Object? raw) {
  if (raw is! Map) return null;
  return switch (raw['kind']) {
    'started' => const SpeechStarted(),
    'partial' => SpeechPartial('${raw['text'] ?? ''}'),
    'final' => SpeechFinal([
      for (final h in (raw['hypotheses'] as List?) ?? const <Object?>[]) '$h',
    ]),
    'failed' => SpeechFailed(
      ListenFailure.values.firstWhere(
        (f) => f.name == raw['failure'],
        orElse: () => ListenFailure.internal,
      ),
    ),
    _ => null,
  };
}

class AndroidPermissionGate implements PermissionGate {
  static PermissionState _parse(String? s) => switch (s) {
    'granted' => PermissionState.granted,
    'deniedForever' => PermissionState.deniedForever,
    _ => PermissionState.denied,
  };

  @override
  Future<PermissionState> status(AppPermission permission) async => _parse(
    await _native.invokeMethod<String>('permissionStatus', permission.name),
  );

  @override
  Future<PermissionState> request(AppPermission permission) async => _parse(
    await _native.invokeMethod<String>('requestPermission', permission.name),
  );

  @override
  Future<void> openAppSettings() =>
      _native.invokeMethod<void>('openAppSettings');
}

class AndroidAddressBook implements AddressBook {
  @override
  Future<List<Contact>> loadAll() async {
    final raw =
        await _native.invokeListMethod<Object?>('loadContacts') ?? const [];
    return [
      for (final m in raw)
        if (m is Map) ?contactFromChannel(m),
    ];
  }

  @override
  Future<Contact?> lookup(String key) async {
    final raw = await _native.invokeMethod<Object?>('lookupContact', key);
    return raw is Map ? contactFromChannel(raw) : null;
  }

  @override
  Stream<void> get changes =>
      _contactsEvents.receiveBroadcastStream().map((_) {});

  @override
  Future<bool> openContactsApp() async =>
      await _native.invokeMethod<bool>('openContactsApp') ?? false;
}

/// A contact as `ContactsReader.kt` sends it; null when it has no number.
Contact? contactFromChannel(Map<Object?, Object?> m) {
  final phones = dedupePhones([
    for (final p in (m['phones'] as List?) ?? const <Object?>[])
      if (p is Map && '${p['number'] ?? ''}'.trim().isNotEmpty)
        PhoneEntry(
          number: '${p['number']}'.trim(),
          label: PhoneLabel.values.firstWhere(
            (l) => l.name == p['label'],
            orElse: () => PhoneLabel.other,
          ),
          customLabel: p['customLabel'] as String?,
          primary: p['primary'] == true,
        ),
  ]);
  final name = '${m['name'] ?? ''}'.trim();
  if (phones.isEmpty || name.isEmpty) return null;
  return Contact(
    key: '${m['key']}',
    name: name,
    altNames: [
      for (final a in (m['altNames'] as List?) ?? const <Object?>[]) '$a',
    ],
    phones: phones,
    starred: m['starred'] == true,
  );
}

class AndroidSimDirectory implements SimDirectory {
  @override
  Future<SimLookup> sims() async {
    final raw =
        await _native.invokeMapMethod<String, Object?>('sims') ?? const {};
    if (raw['known'] != true) return const SimsUnknown();
    return SimsKnown([
      for (final s in (raw['sims'] as List?) ?? const <Object?>[])
        if (s is Map)
          SimCard(
            id: '${s['id']}',
            label: '${s['label'] ?? ''}',
            slot: s['slot'] as int?,
            color: s['color'] as int?,
          ),
    ]);
  }
}

class AndroidCallPlacer implements CallPlacer {
  @override
  Future<CallOutcome> placeCall(String number, {String? simId}) async {
    final answer = await _native.invokeMethod<String>('placeCall', {
      'number': number,
      'simId': simId,
    });
    return switch (answer) {
      'placed' => CallOutcome.placed,
      'permissionMissing' => CallOutcome.permissionMissing,
      _ => CallOutcome.failed,
    };
  }

  @override
  Future<bool> openDialer(String number) async =>
      await _native.invokeMethod<bool>('openDialer', number) ?? false;

  @override
  Future<Set<String>> emergencyAmong(List<String> numbers) async {
    final raw = await _native.invokeListMethod<String>(
      'emergencyAmong',
      numbers,
    );
    return {...?raw};
  }
}
