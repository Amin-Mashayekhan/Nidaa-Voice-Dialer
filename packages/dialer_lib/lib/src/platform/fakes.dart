/// In-memory stand-ins for every platform service. Used by the tests, by
/// screenshots, and wherever a platform has no real implementation.
///
/// Each fake can misbehave the way the real service does: fail, answer
/// late, be refused (guide, 2).
library;

import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/platform/services.dart';

class FakeSpeechEngine implements SpeechEngine {
  SpeechAvailability availabilityAnswer = SpeechAvailability.available;

  /// What the next [listen] sends, in order. When it does not end in a
  /// final or failed event, the session stays open until [emit] ends it.
  List<SpeechEvent> script = [
    const SpeechStarted(),
    SpeechFinal(const ['علی']),
  ];

  final List<String> languagesHeard = [];
  int cancels = 0;
  StreamController<SpeechEvent>? _session;

  bool get isListening => _session != null;

  @override
  Future<SpeechAvailability> availability(String languageTag) async =>
      availabilityAnswer;

  @override
  Stream<SpeechEvent> listen(String languageTag) {
    languagesHeard.add(languageTag);
    final controller = StreamController<SpeechEvent>();
    _session = controller;
    scheduleMicrotask(() {
      for (final e in script) {
        if (controller.isClosed) return;
        controller.add(e);
        if (e is SpeechFinal || e is SpeechFailed) {
          _end(controller);
          return;
        }
      }
    });
    return controller.stream;
  }

  /// Sends [event] into the open session (for scripts that wait).
  void emit(SpeechEvent event) {
    final c = _session;
    if (c == null) return;
    c.add(event);
    if (event is SpeechFinal || event is SpeechFailed) _end(c);
  }

  void _end(StreamController<SpeechEvent> c) {
    if (identical(_session, c)) _session = null;
    unawaited(c.close());
  }

  @override
  Future<void> cancel() async {
    cancels++;
    final c = _session;
    if (c != null) _end(c);
  }
}

class FakePermissionGate implements PermissionGate {
  FakePermissionGate({Map<AppPermission, PermissionState>? states})
    : states =
          states ??
          {for (final p in AppPermission.values) p: PermissionState.granted};

  final Map<AppPermission, PermissionState> states;

  /// What a request turns the state into; granted when absent.
  final Map<AppPermission, PermissionState> answers = {};
  final List<AppPermission> requested = [];
  int settingsOpened = 0;

  @override
  Future<PermissionState> status(AppPermission permission) async =>
      states[permission] ?? PermissionState.denied;

  @override
  Future<PermissionState> request(AppPermission permission) async {
    requested.add(permission);
    final current = states[permission] ?? PermissionState.denied;
    if (current != PermissionState.denied) return current;
    final next = answers[permission] ?? PermissionState.granted;
    states[permission] = next;
    return next;
  }

  @override
  Future<void> openAppSettings() async => settingsOpened++;
}

class FakeAddressBook implements AddressBook {
  FakeAddressBook([List<Contact> contacts = const []])
    : contacts = List.of(contacts);

  List<Contact> contacts;
  int loads = 0;
  int lookups = 0;
  Exception? loadError;
  int contactsAppOpened = 0;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  bool get observed => _changes.hasListener;

  /// Changes the book and tells whoever listens, as the system would.
  void replace(List<Contact> next) {
    contacts = List.of(next);
    _changes.add(null);
  }

  @override
  Future<List<Contact>> loadAll() async {
    loads++;
    final error = loadError;
    if (error != null) throw error;
    return List.of(contacts);
  }

  @override
  Future<Contact?> lookup(String key) async {
    lookups++;
    for (final c in contacts) {
      if (c.key == key) return c;
    }
    return null;
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<bool> openContactsApp() async {
    contactsAppOpened++;
    return true;
  }
}

class FakeContactsFilePicker implements ContactsFilePicker {
  PickedFile? next;
  bool unavailable = false;
  final Map<String, String> files = {};
  int picks = 0;

  @override
  Future<PickedFile?> pick() async {
    picks++;
    if (unavailable) throw const FilePickerUnavailable();
    return next;
  }

  @override
  Future<String?> read(String path) async => files[path];
}

class FakeSimDirectory implements SimDirectory {
  FakeSimDirectory([SimLookup? lookup])
    : lookup =
          lookup ??
          SimsKnown(const [SimCard(id: 'sim1', label: 'SIM', slot: 1)]);

  SimLookup lookup;
  int reads = 0;

  @override
  Future<SimLookup> sims() async {
    reads++;
    return lookup;
  }
}

/// One call the fake was asked to place.
class PlacedCall {
  const PlacedCall(this.number, this.simId);
  final String number;
  final String? simId;
}

class FakeCallPlacer implements CallPlacer {
  CallOutcome outcome = CallOutcome.placed;
  bool dialerAvailable = true;
  Set<String> emergency = {};
  final List<PlacedCall> placed = [];
  final List<String> dialed = [];

  @override
  Future<CallOutcome> placeCall(String number, {String? simId}) async {
    placed.add(PlacedCall(number, simId));
    return outcome;
  }

  @override
  Future<bool> openDialer(String number) async {
    if (!dialerAvailable) return false;
    dialed.add(number);
    return true;
  }

  @override
  Future<Set<String>> emergencyAmong(List<String> numbers) async =>
      numbers.where(emergency.contains).toSet();
}

class MemoryDocumentStore implements DocumentStore {
  final Map<String, String> documents = {};
  final Map<String, String> setAsideDocuments = {};
  bool failWrites = false;
  int writes = 0;

  @override
  Future<String?> read(String name) async => documents[name];

  @override
  Future<void> write(String name, String text) async {
    writes++;
    if (failWrites) throw StateError('disk full');
    documents[name] = text;
  }

  @override
  Future<void> setAside(String name) async {
    final text = documents.remove(name);
    if (text != null) setAsideDocuments[name] = text;
  }
}

class FixedClock implements Clock {
  FixedClock(this.now);
  DateTime now;
  @override
  DateTime nowUtc() => now.toUtc();
}

/// A full set of fakes, each reachable for the test to steer.
class FakeServices {
  FakeServices({
    this.capabilities = PlatformCapabilities.android,
    List<Contact> contacts = const [],
  }) : addressBook = FakeAddressBook(contacts);

  final PlatformCapabilities capabilities;
  final FakeSpeechEngine speech = FakeSpeechEngine();
  final FakePermissionGate permissions = FakePermissionGate();
  final FakeAddressBook addressBook;
  final FakeContactsFilePicker filePicker = FakeContactsFilePicker();
  final FakeSimDirectory sims = FakeSimDirectory();
  final FakeCallPlacer calls = FakeCallPlacer();
  final MemoryDocumentStore documents = MemoryDocumentStore();
  final FixedClock clock = FixedClock(DateTime.utc(2026, 12, 8, 9));

  PlatformServices get services => PlatformServices(
    capabilities: capabilities,
    speech: speech,
    permissions: permissions,
    addressBook: capabilities.readsAddressBook ? addressBook : null,
    filePicker: capabilities.opensContactsFile ? filePicker : null,
    sims: sims,
    calls: calls,
    documents: documents,
    clock: clock,
    platformLabel: 'fake',
  );
}
