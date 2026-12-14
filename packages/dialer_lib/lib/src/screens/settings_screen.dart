import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/platform/services.dart';
import 'package:dialer_lib/src/screens/about_screen.dart';
import 'package:dialer_lib/src/screens/contacts_file.dart';
import 'package:dialer_lib/src/screens/onboarding_screen.dart';
import 'package:dialer_lib/src/screens/privacy_screen.dart';
import 'package:dialer_lib/src/ui/dialogs.dart';
import 'package:dialer_lib/src/ui/widgets.dart';
import 'package:flutter/material.dart';

/// Settings. Shows only what this platform has (plan, 6).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final AppModel _model;
  late final AppLifecycleListener _lifecycle;
  Map<AppPermission, PermissionState> _permissions = const {};

  /// Whether a speech service exists here at all; null until known.
  bool? _speechExists;

  @override
  void initState() {
    super.initState();
    _model = AppScope.of(context);
    // The person may have changed a permission in the system settings.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_readPermissions()),
    );
    unawaited(_readPermissions());
    unawaited(_checkSpeech());
  }

  /// Only "no service at all" hides the switch; a missing language is said
  /// when the person tries to speak.
  Future<void> _checkSpeech() async {
    if (_model.services.capabilities.speechKind == SpeechKind.none) return;
    SpeechAvailability answer;
    try {
      answer = await _model.services.speech.availability(
        _model.speechLanguageTag,
      );
    } on Object catch (e) {
      _model.log.warn('speech availability failed: ${e.runtimeType}');
      answer = SpeechAvailability.unavailable;
    }
    if (mounted) {
      setState(() => _speechExists = answer != SpeechAvailability.unavailable);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  List<AppPermission> get _shownPermissions {
    final caps = _model.services.capabilities;
    if (!caps.hasPermissions) return const [];
    return [
      if (caps.readsAddressBook) AppPermission.contacts,
      if (caps.speechKind == SpeechKind.device) AppPermission.microphone,
      if (caps.canCallDirectly) AppPermission.phone,
    ];
  }

  Future<void> _readPermissions() async {
    final next = <AppPermission, PermissionState>{};
    for (final p in _shownPermissions) {
      try {
        next[p] = await _model.services.permissions.status(p);
      } on Object catch (e) {
        _model.log.warn('permission status failed: ${e.runtimeType}');
      }
    }
    if (mounted) setState(() => _permissions = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caps = _model.services.capabilities;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([_model.settings, _model.addressBook]),
        builder: (context, _) {
          final s = _model.settings.settings;
          final languages = languageNames(l10n);
          final themes = {
            ThemeChoice.system: l10n.themeSystem,
            ThemeChoice.light: l10n.themeLight,
            ThemeChoice.dark: l10n.themeDark,
          };
          final speechLanguages = {
            SpeechLanguage.auto: l10n.speechLanguageAuto,
            SpeechLanguage.fa: 'فارسی',
            SpeechLanguage.ar: 'العربية',
            SpeechLanguage.en: 'English',
          };
          final systemSpeechName = caps.speechKind == SpeechKind.browser
              ? l10n.speechSystemBrowser
              : l10n.speechSystemDevice;
          final book = _model.addressBook;
          return ContentWidth(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.settingsLanguage),
                  subtitle: Text(languages[s.language]!),
                  onTap: () async {
                    final v = await chooseOne(
                      context,
                      title: l10n.settingsLanguage,
                      options: languages,
                      current: s.language,
                    );
                    if (v != null) _model.settings.setLanguage(v);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(l10n.settingsTheme),
                  subtitle: Text(themes[s.theme]!),
                  onTap: () async {
                    final v = await chooseOne(
                      context,
                      title: l10n.settingsTheme,
                      options: themes,
                      current: s.theme,
                    );
                    if (v != null) _model.settings.setTheme(v);
                  },
                ),
                if (caps.speechKind != SpeechKind.none &&
                    _speechExists == false) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.mic_off_outlined),
                    title: Text(l10n.settingsSpeech),
                    subtitle: Text(l10n.speechNotAvailableHere),
                  ),
                ],
                if (caps.speechKind != SpeechKind.none &&
                    _speechExists == true) ...[
                  const Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.mic_none),
                    title: Text(l10n.settingsSpeech),
                    subtitle: Text(
                      s.systemSpeechAllowed ? systemSpeechName : l10n.speechOff,
                    ),
                    value: s.systemSpeechAllowed,
                    onChanged: (on) async {
                      if (on) {
                        await askToTurnOnSpeech(context);
                      } else {
                        _model.settings.disableSpeech();
                      }
                    },
                  ),
                  if (s.systemSpeechAllowed)
                    ListTile(
                      leading: const Icon(Icons.translate),
                      title: Text(l10n.settingsSpeechLanguage),
                      subtitle: Text(speechLanguages[s.speechLanguage]!),
                      onTap: () async {
                        final v = await chooseOne(
                          context,
                          title: l10n.settingsSpeechLanguage,
                          options: speechLanguages,
                          current: s.speechLanguage,
                        );
                        if (v != null) _model.settings.setSpeechLanguage(v);
                      },
                    ),
                ],
                if (_shownPermissions.isNotEmpty) ...[
                  const Divider(),
                  _SectionTitle(l10n.settingsPermissions),
                  for (final p in _shownPermissions)
                    ListTile(
                      leading: Icon(switch (p) {
                        AppPermission.contacts => Icons.contacts_outlined,
                        AppPermission.microphone => Icons.mic_none,
                        AppPermission.phone => Icons.phone_outlined,
                      }),
                      title: Text(switch (p) {
                        AppPermission.contacts => l10n.permContacts,
                        AppPermission.microphone => l10n.permMicrophone,
                        AppPermission.phone => l10n.permPhone,
                      }),
                      // Not "not allowed" before the system has answered.
                      subtitle: Text(switch (_permissions[p]) {
                        PermissionState.granted => l10n.permGranted,
                        PermissionState.deniedForever => l10n.permDeniedForever,
                        PermissionState.denied => l10n.permDenied,
                        null => l10n.permChecking,
                      }),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () => unawaited(
                        _model.services.permissions.openAppSettings(),
                      ),
                    ),
                ],
                if (caps.opensContactsFile) ...[
                  const Divider(),
                  _SectionTitle(l10n.settingsAddressBook),
                  ListTile(
                    leading: const Icon(Icons.contact_page_outlined),
                    title: Text(book.fileName ?? l10n.addressBookNone),
                    subtitle: book.isReady
                        ? Text(l10n.addressBookCount(book.count))
                        : null,
                  ),
                  ListTile(
                    leading: const Icon(Icons.folder_open_outlined),
                    title: Text(l10n.addressBookOpenOther),
                    onTap: () => unawaited(openContactsFile(context)),
                  ),
                  if (caps.remembersContactsFile && s.addressBookPath != null)
                    ListTile(
                      leading: const Icon(Icons.link_off),
                      title: Text(l10n.addressBookForget),
                      onTap: book.forgetFile,
                    ),
                ],
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.settingsPrivacy),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.settingsAbout),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}
