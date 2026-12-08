/// What the app needs from the operating system, as interfaces. Each has a
/// real implementation per platform (in the app package) and an in-memory
/// fake (`fakes.dart`). Screens ask [PlatformCapabilities] what exists,
/// never which operating system this is.
library;

import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:meta/meta.dart';

/// What this platform can do. Options a platform lacks are hidden.
@immutable
class PlatformCapabilities {
  const PlatformCapabilities({
    required this.readsAddressBook,
    required this.opensContactsFile,
    required this.remembersContactsFile,
    required this.canCallDirectly,
    required this.choosesSim,
    required this.hasTelephony,
    required this.hasPermissions,
    required this.speechKind,
  });

  /// The app may read the system's address book (Android).
  final bool readsAddressBook;

  /// The person opens a .vcf file instead (web, desktop).
  final bool opensContactsFile;

  /// The file is read again at the next start (desktop; a web page cannot
  /// keep a file).
  final bool remembersContactsFile;

  /// The app can place a call itself (Android, with the call permission in
  /// this build). Otherwise the number goes to the dialer or "tel:" link.
  final bool canCallDirectly;

  /// The app can list the SIMs.
  final bool choosesSim;

  /// The device can make phone calls at all. A tablet without a modem or a
  /// desktop without a phone link app hands "tel:" links to whatever the
  /// system has; this is about the device itself.
  final bool hasTelephony;

  /// The system has run-time permissions the app asks for (Android).
  final bool hasPermissions;

  /// Which speech service could exist here; whether it really does is
  /// asked of [SpeechEngine.availability].
  final SpeechKind speechKind;

  /// For tests and screenshots.
  static const PlatformCapabilities android = PlatformCapabilities(
    readsAddressBook: true,
    opensContactsFile: false,
    remembersContactsFile: false,
    canCallDirectly: true,
    choosesSim: true,
    hasTelephony: true,
    hasPermissions: true,
    speechKind: SpeechKind.device,
  );

  static const PlatformCapabilities browser = PlatformCapabilities(
    readsAddressBook: false,
    opensContactsFile: true,
    remembersContactsFile: false,
    canCallDirectly: false,
    choosesSim: false,
    hasTelephony: false,
    hasPermissions: false,
    speechKind: SpeechKind.browser,
  );

  static const PlatformCapabilities desktop = PlatformCapabilities(
    readsAddressBook: false,
    opensContactsFile: true,
    remembersContactsFile: true,
    canCallDirectly: false,
    choosesSim: false,
    hasTelephony: false,
    hasPermissions: false,
    speechKind: SpeechKind.none,
  );
}

enum SpeechKind {
  /// No speech service in this build; typing only.
  none,

  /// The device's recogniser (Android's `SpeechRecognizer`).
  device,

  /// The browser's Web Speech API.
  browser,
}

// ------------------------------------------------------------------ speech

enum SpeechAvailability {
  available,

  /// The service exists but does not know the language.
  languageUnsupported,

  /// No service at all.
  unavailable,
}

@immutable
sealed class SpeechEvent {
  const SpeechEvent();
}

/// The microphone is on.
final class SpeechStarted extends SpeechEvent {
  const SpeechStarted();
}

final class SpeechPartial extends SpeechEvent {
  const SpeechPartial(this.text);
  final String text;
}

/// The guesses, best first. Ends the session.
final class SpeechFinal extends SpeechEvent {
  SpeechFinal(List<String> hypotheses)
    : hypotheses = List.unmodifiable(hypotheses);
  final List<String> hypotheses;
}

/// Ends the session.
final class SpeechFailed extends SpeechEvent {
  const SpeechFailed(this.failure);
  final ListenFailure failure;
}

/// Turns speech into text. One session at a time.
abstract interface class SpeechEngine {
  /// Whether [languageTag] (BCP 47, such as "fa-IR") can be heard here.
  Future<SpeechAvailability> availability(String languageTag);

  /// Starts listening. The stream ends after one [SpeechFinal] or
  /// [SpeechFailed]. Never gets the contacts' names (plan, 7).
  Stream<SpeechEvent> listen(String languageTag);

  /// Stops the session and releases the microphone. Safe to call when
  /// nothing is running.
  Future<void> cancel();
}

// ------------------------------------------------------------- permissions

enum AppPermission { contacts, microphone, phone }

enum PermissionState {
  granted,
  denied,

  /// The system no longer shows its question; only its settings can
  /// change it.
  deniedForever,
}

abstract interface class PermissionGate {
  /// Asked every time the app comes back: the system may have taken a
  /// permission back meanwhile. Never stored.
  Future<PermissionState> status(AppPermission permission);

  /// Shows the system's question. Call only right after the person
  /// pressed a button that says what it is for.
  Future<PermissionState> request(AppPermission permission);

  /// Opens this app's page in the system settings.
  Future<void> openAppSettings();
}

// ---------------------------------------------------------------- contacts

/// The system address book (Android).
abstract interface class AddressBook {
  /// Every contact that has a number. Read in the background.
  Future<List<Contact>> loadAll();

  /// The contact as it is now, or null when it is gone.
  Future<Contact?> lookup(String key);

  /// Fires when the address book changes. Listening registers an observer
  /// with the system; cancelling the subscription removes it.
  Stream<void> get changes;

  /// Opens the system's contacts app.
  Future<bool> openContactsApp();
}

/// A .vcf file the person chose.
@immutable
class PickedFile {
  const PickedFile({required this.text, this.path, this.name});

  /// The file's text.
  final String text;

  /// Where it is, on a desktop; null in a browser.
  final String? path;

  /// The file name, for display.
  final String? name;
}

/// Opening a contacts file (web, desktop).
abstract interface class ContactsFilePicker {
  /// Lets the person choose a file. Null when they cancelled.
  /// Throws [FilePickerUnavailable] when there is no chooser.
  Future<PickedFile?> pick();

  /// Reads a file chosen before, by its path. Null when it is gone.
  Future<String?> read(String path);
}

class FilePickerUnavailable implements Exception {
  const FilePickerUnavailable();
}

/// The most a contacts file may weigh. A larger file is not an address
/// book; reading it would only hang the app.
const int maxContactsFileBytes = 32 * 1024 * 1024;

// ------------------------------------------------------------------- calls

abstract interface class SimDirectory {
  /// Read fresh each time: a SIM may have been removed.
  Future<SimLookup> sims();
}

abstract interface class CallPlacer {
  /// Places the call with [simId], or lets the system choose when null.
  Future<CallOutcome> placeCall(String number, {String? simId});

  /// Opens the system dialer (or the "tel:" handler) with [number] filled
  /// in. The person presses call there. False when nothing can open it.
  Future<bool> openDialer(String number);

  /// Which of [numbers] the system calls emergency numbers.
  Future<Set<String>> emergencyAmong(List<String> numbers);
}

// ----------------------------------------------------------------- storage

/// Small named text documents: the settings and the call memory.
abstract interface class DocumentStore {
  /// The document, or null when there is none.
  Future<String?> read(String name);

  /// Replaces the document whole. On a disk, atomically.
  Future<void> write(String name, String text);

  /// Keeps a damaged document under another name, so it is not overwritten
  /// and can be looked at later.
  Future<void> setAside(String name);
}

// -------------------------------------------------------------------- time

/// The one way to learn the time. Only [SystemClock] reads the system
/// clock; a test enforces it.
abstract interface class Clock {
  DateTime nowUtc();
}

class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

// ------------------------------------------------------------------ bundle

/// Everything the platform provides, handed to the library at start-up.
@immutable
class PlatformServices {
  const PlatformServices({
    required this.capabilities,
    required this.speech,
    required this.permissions,
    required this.addressBook,
    required this.filePicker,
    required this.sims,
    required this.calls,
    required this.documents,
    this.clock = const SystemClock(),
    this.platformLabel = 'unknown',
  });

  final PlatformCapabilities capabilities;
  final SpeechEngine speech;
  final PermissionGate permissions;

  /// Null where [PlatformCapabilities.readsAddressBook] is false.
  final AddressBook? addressBook;

  /// Null where [PlatformCapabilities.opensContactsFile] is false.
  final ContactsFilePicker? filePicker;
  final SimDirectory sims;
  final CallPlacer calls;
  final DocumentStore documents;
  final Clock clock;

  /// For the diagnostics report only ("android 34", "web", "linux").
  final String platformLabel;
}
