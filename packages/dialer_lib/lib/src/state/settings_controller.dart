import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/state/app_log.dart';
import 'package:flutter/foundation.dart';

/// The one writer of the settings document (plan, 6, T4). Everything else
/// reads [settings]. Each change is a named method called from something
/// the person did; nothing changes a setting on its own.
///
/// Writes run one after another; a failed write does not block the next,
/// and the person is told once (plan, 10: "storage full").
class SettingsController extends ChangeNotifier {
  SettingsController(this._store, this._clock, this._log);

  static const String documentName = 'settings';

  final DocumentStore _store;
  final Clock _clock;
  final AppLog _log;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  /// Set when the stored file could not be read and was set aside.
  bool damagedOnLoad = false;

  /// Set when a write failed; the screen shows it once and clears it.
  bool writeFailed = false;

  Future<void> _writes = Future.value();

  Future<void> load() async {
    try {
      final text = await _store.read(documentName);
      if (text != null) _settings = AppSettingsCodec.decode(text);
    } on UnreadableDocument catch (e) {
      _log.warn('settings unreadable (${e.reason}); set aside');
      damagedOnLoad = true;
      try {
        await _store.setAside(documentName);
      } on Object catch (e) {
        _log.warn('setting aside failed: ${e.runtimeType}');
      }
    } on Object catch (e) {
      _log.warn('settings read failed: ${e.runtimeType}');
    }
    notifyListeners();
  }

  void _update(AppSettings next) {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
    final text = AppSettingsCodec.encode(next);
    _writes = _writes.then((_) async {
      try {
        await _store.write(documentName, text);
      } on Object catch (e) {
        _log.warn('settings write failed: ${e.runtimeType}');
        writeFailed = true;
        notifyListeners();
      }
    });
  }

  /// Waits for every write asked for so far.
  Future<void> flush() => _writes;

  void acknowledgeProblems() {
    if (!damagedOnLoad && !writeFailed) return;
    damagedOnLoad = false;
    writeFailed = false;
    notifyListeners();
  }

  void setLanguage(AppLanguage language) =>
      _update(_settings.copyWith(language: language));

  void setTheme(ThemeChoice theme) => _update(_settings.copyWith(theme: theme));

  void setSpeechLanguage(SpeechLanguage language) =>
      _update(_settings.copyWith(speechLanguage: language));

  /// The person pressed "agree" on the privacy notice.
  void acceptPrivacyNotice() => _update(
    _settings.copyWith(
      privacyNoticeAccepted: currentPrivacyNoticeVersion,
      privacyNoticeAcceptedAtUtc: _clock.nowUtc(),
    ),
  );

  /// The person pressed "turn on" under the speech notice.
  void enableSystemSpeech() => _update(
    _settings.copyWith(
      speech: SpeechChoice.system,
      speechNoticeAccepted: currentSpeechNoticeVersion,
    ),
  );

  void disableSpeech() => _update(_settings.copyWith(speech: SpeechChoice.off));

  void setAddressBookPath(String path) =>
      _update(_settings.copyWith(addressBookPath: path));

  void forgetAddressBookPath() =>
      _update(_settings.copyWith(clearAddressBookPath: true));
}

/// The call counts (plan, 6, T4: `memory`). Losing them costs only the
/// order of equal results, so a damaged document is dropped.
class CallMemoryStore {
  CallMemoryStore(this._store, this._log);

  static const String documentName = 'memory';

  final DocumentStore _store;
  final AppLog _log;
  CallMemory _memory = CallMemory();
  Future<void> _writes = Future.value();

  Map<String, int> get counts => _memory.counts;

  Future<void> load() async {
    try {
      final text = await _store.read(documentName);
      if (text != null) _memory = CallMemoryCodec.decode(text);
    } on Object catch (e) {
      _log.warn('call memory dropped: ${e.runtimeType}');
      _memory = CallMemory();
    }
  }

  void recordCall(String contactKey) {
    _memory = _memory.withCall(contactKey);
    final text = CallMemoryCodec.encode(_memory);
    _writes = _writes.then((_) async {
      try {
        await _store.write(documentName, text);
      } on Object catch (e) {
        _log.warn('call memory write failed: ${e.runtimeType}');
      }
    });
  }

  Future<void> flush() => _writes;
}
