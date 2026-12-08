import 'dart:async';
import 'dart:convert';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/state/app_log.dart';
import 'package:dialer_lib/src/state/match_worker.dart';
import 'package:dialer_lib/src/state/settings_controller.dart';
import 'package:flutter/foundation.dart';

enum AddressBookStatus {
  /// Not started: the privacy notice is not accepted yet.
  notStarted,

  /// Android: the contacts permission is needed.
  needsPermission,

  /// Android: refused for good; only the system settings can change it.
  deniedForever,

  /// Web, desktop: a contacts file is needed.
  needsFile,

  /// Desktop: the remembered file is gone.
  fileMissing,
  loading,
  ready,

  /// Read fine, but no contact has a number.
  empty,
  error,
}

/// What opening a contacts file gave, to tell the person.
@immutable
class ImportReport {
  const ImportReport({
    required this.loaded,
    required this.skipped,
    required this.truncated,
    this.tooLarge = false,
  });
  final int loaded;
  final int skipped;
  final bool truncated;
  final bool tooLarge;
}

/// Owns the contacts while the app runs: reads them, keeps them only in
/// memory, hands them to the [MatchWorker], and follows changes. The only
/// place that registers for address-book changes, and the one that stops.
class AddressBookController extends ChangeNotifier {
  AddressBookController({
    required this._services,
    required this._settings,
    required this._worker,
    required this._log,
    this.changeDelay = const Duration(milliseconds: 600),
  });

  final PlatformServices _services;
  final SettingsController _settings;
  final MatchWorker _worker;
  final AppLog _log;

  /// How long to wait after a change before reading again, so a burst of
  /// edits (a sync) is read once.
  final Duration changeDelay;

  AddressBookStatus _status = AddressBookStatus.notStarted;
  AddressBookStatus get status => _status;

  int _count = 0;
  int get count => _count;

  /// The file's name, for display (web, desktop).
  String? fileName;

  /// The last import, until [clearImportReport].
  ImportReport? importReport;

  /// Contacts by key, for reading one again before a call when there is no
  /// system address book to ask.
  Map<String, Contact> _fromFile = const {};

  StreamSubscription<void>? _changes;
  Timer? _reload;
  int _generation = 0;
  bool _disposed = false;

  bool get isReady => _status == AddressBookStatus.ready;

  MatchWorker get worker => _worker;

  void _set(AddressBookStatus status) {
    if (_disposed) return;
    _status = status;
    notifyListeners();
  }

  /// Starts after the privacy notice was accepted. Asks no question: on
  /// Android it only reads when the permission is already there.
  Future<void> start() async {
    if (_services.capabilities.readsAddressBook) {
      await _checkPermissionAndLoad();
    } else {
      final path = _settings.settings.addressBookPath;
      if (_services.capabilities.remembersContactsFile && path != null) {
        await _openRemembered(path);
      } else if (_status == AddressBookStatus.notStarted) {
        _set(AddressBookStatus.needsFile);
      }
    }
  }

  Future<void> _checkPermissionAndLoad() async {
    final state = await _services.permissions.status(AppPermission.contacts);
    switch (state) {
      case PermissionState.granted:
        if (_status != AddressBookStatus.ready &&
            _status != AddressBookStatus.empty) {
          await _loadFromSystem();
        }
      case PermissionState.denied:
        _forget(AddressBookStatus.needsPermission);
      case PermissionState.deniedForever:
        _forget(AddressBookStatus.deniedForever);
    }
  }

  /// The person pressed "allow access" on the explanation.
  Future<void> requestPermission() async {
    final state = await _services.permissions.request(AppPermission.contacts);
    if (state == PermissionState.granted) {
      await _loadFromSystem();
    } else {
      _forget(
        state == PermissionState.deniedForever
            ? AddressBookStatus.deniedForever
            : AddressBookStatus.needsPermission,
      );
    }
  }

  /// The app came back: the permission may have been taken away.
  Future<void> onResume() async {
    if (_status == AddressBookStatus.notStarted) return;
    if (_services.capabilities.readsAddressBook) {
      await _checkPermissionAndLoad();
    }
  }

  Future<void> retry() => _services.capabilities.readsAddressBook
      ? _checkPermissionAndLoad()
      : start();

  /// Drops the contacts from memory, for example when the permission was
  /// withdrawn.
  void _forget(AddressBookStatus status) {
    unawaited(_changes?.cancel());
    _changes = null;
    _reload?.cancel();
    _generation++;
    _count = 0;
    _fromFile = const {};
    unawaited(_worker.setContacts(const []));
    _set(status);
  }

  Future<void> _loadFromSystem() async {
    final book = _services.addressBook;
    if (book == null) return;
    final generation = ++_generation;
    _set(AddressBookStatus.loading);
    try {
      final contacts = await book.loadAll();
      final count = await _worker.setContacts(contacts);
      if (generation != _generation || _disposed) return;
      _count = count;
      _log.info('address book read: $count contacts');
      _set(count == 0 ? AddressBookStatus.empty : AddressBookStatus.ready);
      _changes ??= book.changes.listen((_) => _scheduleReload());
    } on Object catch (e) {
      if (generation != _generation) return;
      _log.warn('address book read failed: ${e.runtimeType}');
      _set(AddressBookStatus.error);
    }
  }

  void _scheduleReload() {
    _reload?.cancel();
    _reload = Timer(changeDelay, () => unawaited(_reloadQuietly()));
  }

  /// A change while the app is open: read again without showing a spinner;
  /// the old index serves until the new one is ready.
  Future<void> _reloadQuietly() async {
    final book = _services.addressBook;
    if (book == null || _disposed) return;
    final generation = ++_generation;
    try {
      final contacts = await book.loadAll();
      final count = await _worker.setContacts(contacts);
      if (generation != _generation || _disposed) return;
      _count = count;
      _set(count == 0 ? AddressBookStatus.empty : AddressBookStatus.ready);
    } on Object catch (e) {
      _log.warn('address book reread failed: ${e.runtimeType}');
    }
  }

  // ------------------------------------------------------------- files

  /// The person pressed "open contacts file". Throws
  /// [FilePickerUnavailable] when there is no chooser.
  Future<ImportReport?> openFile() async {
    final picker = _services.filePicker;
    if (picker == null) return null;
    final picked = await picker.pick();
    if (picked == null) return null;
    return await _import(picked.text, path: picked.path, name: picked.name);
  }

  /// A path typed by the person (desktop without a file chooser).
  Future<ImportReport?> openPath(String path) async {
    final picker = _services.filePicker;
    if (picker == null) return null;
    final text = await picker.read(path);
    if (text == null) {
      _set(AddressBookStatus.fileMissing);
      return null;
    }
    return await _import(
      text,
      path: path,
      name: path.split(RegExp(r'[\\/]')).last,
    );
  }

  Future<void> _openRemembered(String path) async {
    final picker = _services.filePicker;
    if (picker == null) return;
    _set(AddressBookStatus.loading);
    String? text;
    try {
      text = await picker.read(path);
    } on Object catch (e) {
      _log.warn('remembered file unreadable: ${e.runtimeType}');
    }
    if (text == null) {
      _set(AddressBookStatus.fileMissing);
      return;
    }
    await _import(
      text,
      path: path,
      name: path.split(RegExp(r'[\\/]')).last,
      remember: false,
    );
  }

  Future<ImportReport> _import(
    String text, {
    String? path,
    String? name,
    bool remember = true,
  }) async {
    if (utf8.encode(text).length > maxContactsFileBytes) {
      const report = ImportReport(
        loaded: 0,
        skipped: 0,
        truncated: false,
        tooLarge: true,
      );
      importReport = report;
      notifyListeners();
      return report;
    }
    final generation = ++_generation;
    _set(AddressBookStatus.loading);
    final result = parseVCards(text);
    final count = await _worker.setContacts(result.contacts);
    final report = ImportReport(
      loaded: count,
      skipped: result.skipped,
      truncated: result.truncated,
    );
    if (generation != _generation || _disposed) return report;
    _fromFile = {for (final c in result.contacts) c.key: c};
    _count = count;
    fileName = name;
    importReport = report;
    _log.info('contacts file read: $count contacts, ${result.skipped} skipped');
    if (count > 0 &&
        remember &&
        path != null &&
        _services.capabilities.remembersContactsFile) {
      _settings.setAddressBookPath(path);
    }
    _set(count == 0 ? AddressBookStatus.needsFile : AddressBookStatus.ready);
    return report;
  }

  void clearImportReport() {
    importReport = null;
    notifyListeners();
  }

  /// The person pressed "forget this file".
  void forgetFile() {
    _settings.forgetAddressBookPath();
    fileName = null;
    _forget(AddressBookStatus.needsFile);
  }

  // ------------------------------------------------------------ lookup

  /// The contact as it is now, by key; null when it is gone.
  Future<Contact?> lookup(String key) async {
    final book = _services.addressBook;
    if (book != null) return await book.lookup(key);
    return _fromFile[key];
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_changes?.cancel());
    _reload?.cancel();
    super.dispose();
  }
}
