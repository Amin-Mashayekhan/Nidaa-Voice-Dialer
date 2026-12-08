import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/state/address_book_controller.dart';
import 'package:dialer_lib/src/state/app_log.dart';
import 'package:dialer_lib/src/state/dialer_controller.dart';
import 'package:dialer_lib/src/state/match_worker.dart';
import 'package:dialer_lib/src/state/settings_controller.dart';
import 'package:flutter/widgets.dart';

/// The app's name and version, for the About page and the diagnostics
/// report. A test keeps [version] equal to the app's pubspec.
abstract final class AppInfo {
  static const String name = 'Nidaa';
  static const String version = '0.1.0';
}

/// The screens' language for a [SpeechLanguage] of `auto`.
const Map<String, String> speechTagForLanguage = {
  'fa': 'fa-IR',
  'ar': 'ar-SA',
  'en': 'en-US',
};

/// Everything the screens use, built once at start-up and closed once at
/// the end. Screens reach it through [AppScope.of].
class AppModel {
  AppModel({required this.services, MatchWorker? worker})
    : log = AppLog(services.clock) {
    settings = SettingsController(services.documents, services.clock, log);
    memory = CallMemoryStore(services.documents, log);
    addressBook = AddressBookController(
      services: services,
      settings: settings,
      worker: worker ?? createMatchWorker(),
      log: log,
    );
    dialer = DialerController(
      services: services,
      settings: settings,
      addressBook: addressBook,
      memory: memory,
      log: log,
      speechLanguageTag: () => speechLanguageTag,
    );
  }

  final PlatformServices services;
  final AppLog log;
  late final SettingsController settings;
  late final CallMemoryStore memory;
  late final AddressBookController addressBook;
  late final DialerController dialer;

  /// The language the screens show now ("en", "ar" or "fa"). Set by the
  /// app whenever it resolves the locale.
  String screenLanguage = 'en';

  /// The language tag the recogniser listens for.
  String get speechLanguageTag => switch (settings.settings.speechLanguage) {
    SpeechLanguage.auto => speechTagForLanguage[screenLanguage] ?? 'en-US',
    SpeechLanguage.fa => 'fa-IR',
    SpeechLanguage.ar => 'ar-SA',
    SpeechLanguage.en => 'en-US',
  };

  bool get privacyAccepted => settings.settings.privacyAccepted;

  /// Reads what was saved. Starts reading the contacts only if the privacy
  /// notice was accepted before.
  Future<void> load() async {
    await settings.load();
    await memory.load();
    log.info(
      'started on ${services.platformLabel}, version ${AppInfo.version}',
    );
    if (privacyAccepted) await addressBook.start();
  }

  /// The person agreed to the privacy notice.
  Future<void> acceptPrivacy() async {
    settings.acceptPrivacyNotice();
    await addressBook.start();
  }

  Future<void> dispose() async {
    dialer.dispose();
    addressBook.dispose();
    await settings.flush();
    await memory.flush();
    await addressBook.worker.dispose();
    settings.dispose();
  }

  /// The report a person may copy for a bug report. Holds no name, no
  /// number, nothing heard or typed, and no file path (plan, 9).
  String diagnostics() {
    final s = settings.settings;
    return [
      '${AppInfo.name} ${AppInfo.version}',
      'platform: ${services.platformLabel}',
      'screen language: $screenLanguage (setting: ${s.language.name})',
      'theme: ${s.theme.name}',
      'speech: ${s.speech.name}, listens for: ${s.speechLanguage.name}',
      'privacy notice: v${s.privacyNoticeAccepted}',
      'contacts: ${addressBook.status.name}, ${addressBook.count}',
      '--- log ---',
      ...log.lines,
    ].join('\n');
  }
}

/// Hands the [AppModel] down the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({required this.model, required super.child, super.key});

  final AppModel model;

  static AppModel of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope above this widget.');
    return scope!.model;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => model != oldWidget.model;
}
