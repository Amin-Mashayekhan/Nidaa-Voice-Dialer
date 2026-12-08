/// What the person chose, and how it is written to disk (plan, 6, T4).
///
/// Read leniently: an unknown field is ignored, a bad value falls back to
/// its default. A file of a newer format than this code knows is treated as
/// damaged (plan, 13): the caller keeps it aside and starts from defaults.
library;

import 'dart:convert';

import 'package:meta/meta.dart';

/// The language of the screens.
enum AppLanguage {
  /// Follow the system when it is one of the three, English otherwise.
  system,
  en,
  ar,
  fa,
}

enum ThemeChoice { system, light, dark }

/// Where speech is turned into text.
enum SpeechChoice {
  /// No speech; typing only.
  off,

  /// The recogniser the device or browser provides. It may send the audio
  /// to its maker's servers; the person is told before choosing it.
  system,
}

/// The language the recogniser listens for.
enum SpeechLanguage {
  /// The language of the screens.
  auto,
  fa,
  ar,
  en,
}

/// The version of the texts the person accepts before the contacts are
/// read. A change of those texts raises it, and the person is asked again.
const int currentPrivacyNoticeVersion = 1;

/// The version of the notice shown before the system recogniser is chosen.
const int currentSpeechNoticeVersion = 1;

/// The person's choices. Never holds a contact's name or number.
@immutable
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.system,
    this.theme = ThemeChoice.system,
    this.speech = SpeechChoice.off,
    this.speechLanguage = SpeechLanguage.auto,
    this.privacyNoticeAccepted = 0,
    this.privacyNoticeAcceptedAtUtc,
    this.speechNoticeAccepted = 0,
    this.addressBookPath,
  });

  final AppLanguage language;
  final ThemeChoice theme;
  final SpeechChoice speech;
  final SpeechLanguage speechLanguage;

  /// The version of the privacy notice the person accepted; 0 for none.
  final int privacyNoticeAccepted;

  /// When it was accepted, in UTC.
  final DateTime? privacyNoticeAcceptedAtUtc;

  /// The version of the speech notice the person accepted; 0 for none.
  final int speechNoticeAccepted;

  /// On a desktop: the vCard file the person opened, read again at each
  /// start. The app keeps where the file is, never a copy of it.
  final String? addressBookPath;

  /// Whether the current privacy notice was accepted.
  bool get privacyAccepted =>
      privacyNoticeAccepted >= currentPrivacyNoticeVersion;

  /// Whether the system recogniser may be used: chosen, and its notice
  /// accepted in its current version.
  bool get systemSpeechAllowed =>
      speech == SpeechChoice.system &&
      speechNoticeAccepted >= currentSpeechNoticeVersion;

  AppSettings copyWith({
    AppLanguage? language,
    ThemeChoice? theme,
    SpeechChoice? speech,
    SpeechLanguage? speechLanguage,
    int? privacyNoticeAccepted,
    DateTime? privacyNoticeAcceptedAtUtc,
    int? speechNoticeAccepted,
    String? addressBookPath,
    bool clearAddressBookPath = false,
  }) => AppSettings(
    language: language ?? this.language,
    theme: theme ?? this.theme,
    speech: speech ?? this.speech,
    speechLanguage: speechLanguage ?? this.speechLanguage,
    privacyNoticeAccepted: privacyNoticeAccepted ?? this.privacyNoticeAccepted,
    privacyNoticeAcceptedAtUtc:
        privacyNoticeAcceptedAtUtc ?? this.privacyNoticeAcceptedAtUtc,
    speechNoticeAccepted: speechNoticeAccepted ?? this.speechNoticeAccepted,
    addressBookPath: clearAddressBookPath
        ? null
        : (addressBookPath ?? this.addressBookPath),
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.theme == theme &&
      other.speech == speech &&
      other.speechLanguage == speechLanguage &&
      other.privacyNoticeAccepted == privacyNoticeAccepted &&
      other.privacyNoticeAcceptedAtUtc == privacyNoticeAcceptedAtUtc &&
      other.speechNoticeAccepted == speechNoticeAccepted &&
      other.addressBookPath == addressBookPath;

  @override
  int get hashCode => Object.hash(
    language,
    theme,
    speech,
    speechLanguage,
    privacyNoticeAccepted,
    privacyNoticeAcceptedAtUtc,
    speechNoticeAccepted,
    addressBookPath,
  );
}

/// Thrown when a stored document cannot be used: not JSON, not an object,
/// or written by a newer version of the app.
class UnreadableDocument implements Exception {
  const UnreadableDocument(this.reason);
  final String reason;
  @override
  String toString() => 'UnreadableDocument: $reason';
}

T _enum<T extends Enum>(List<T> values, Object? raw, T fallback) {
  if (raw is! String) return fallback;
  for (final v in values) {
    if (v.name == raw) return v;
  }
  return fallback;
}

int _nonNegativeInt(Object? raw) => raw is int && raw >= 0 ? raw : 0;

/// Reads the JSON object of a stored document and checks its version.
Map<String, Object?> decodeDocument(
  String text, {
  required int currentVersion,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException catch (e) {
    throw UnreadableDocument('not JSON: ${e.message}');
  }
  if (decoded is! Map<String, Object?>) {
    throw const UnreadableDocument('not an object');
  }
  final version = decoded['formatVersion'];
  if (version is! int || version < 1) {
    throw const UnreadableDocument('no format version');
  }
  if (version > currentVersion) {
    throw UnreadableDocument('format $version is newer than $currentVersion');
  }
  return decoded;
}

/// Writes and reads [AppSettings].
abstract final class AppSettingsCodec {
  /// Raise with every change of layout, add an upgrade step in [decode],
  /// and keep a file of the old version as a test.
  static const int formatVersion = 1;

  static String encode(AppSettings s) => jsonEncode({
    'formatVersion': formatVersion,
    'language': s.language.name,
    'theme': s.theme.name,
    'speech': s.speech.name,
    'speechLanguage': s.speechLanguage.name,
    'privacyNoticeAccepted': s.privacyNoticeAccepted,
    if (s.privacyNoticeAcceptedAtUtc != null)
      'privacyNoticeAcceptedAtUtc': s.privacyNoticeAcceptedAtUtc!
          .toUtc()
          .toIso8601String(),
    'speechNoticeAccepted': s.speechNoticeAccepted,
    if (s.addressBookPath != null) 'addressBookPath': s.addressBookPath,
  });

  /// Throws [UnreadableDocument] when [text] cannot be used.
  static AppSettings decode(String text) {
    final json = decodeDocument(text, currentVersion: formatVersion);
    final acceptedAt = json['privacyNoticeAcceptedAtUtc'];
    final path = json['addressBookPath'];
    return AppSettings(
      language: _enum(AppLanguage.values, json['language'], AppLanguage.system),
      theme: _enum(ThemeChoice.values, json['theme'], ThemeChoice.system),
      speech: _enum(SpeechChoice.values, json['speech'], SpeechChoice.off),
      speechLanguage: _enum(
        SpeechLanguage.values,
        json['speechLanguage'],
        SpeechLanguage.auto,
      ),
      privacyNoticeAccepted: _nonNegativeInt(json['privacyNoticeAccepted']),
      privacyNoticeAcceptedAtUtc: acceptedAt is String
          ? DateTime.tryParse(acceptedAt)?.toUtc()
          : null,
      speechNoticeAccepted: _nonNegativeInt(json['speechNoticeAccepted']),
      addressBookPath: path is String && path.isNotEmpty ? path : null,
    );
  }
}
