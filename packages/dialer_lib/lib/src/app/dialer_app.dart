import 'dart:ui' show PlatformDispatcher;

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/app/scope.dart';
import 'package:dialer_lib/src/screens/home_screen.dart';
import 'package:dialer_lib/src/screens/onboarding_screen.dart';
import 'package:dialer_lib/src/ui/theme.dart';
import 'package:flutter/material.dart';

/// The screens' languages, in the order the system's list is checked.
const List<Locale> appLocales = [Locale('en'), Locale('ar'), Locale('fa')];

/// The language to show: the chosen one, or the first of the system's
/// languages that the app has, or English.
Locale resolveAppLocale(AppLanguage choice, List<Locale> system) {
  switch (choice) {
    case AppLanguage.en:
      return const Locale('en');
    case AppLanguage.ar:
      return const Locale('ar');
    case AppLanguage.fa:
      return const Locale('fa');
    case AppLanguage.system:
      for (final locale in system) {
        for (final supported in appLocales) {
          if (locale.languageCode == supported.languageCode) return supported;
        }
      }
      return const Locale('en');
  }
}

/// The root widget. Rebuilds when a setting or the system's languages
/// change; shows the introduction until the privacy notice is accepted.
class DialerApp extends StatefulWidget {
  const DialerApp({required this.model, super.key});
  final AppModel model;

  @override
  State<DialerApp> createState() => _DialerAppState();
}

class _DialerAppState extends State<DialerApp> with WidgetsBindingObserver {
  List<Locale> _systemLocales = PlatformDispatcher.instance.locales;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    setState(() => _systemLocales = locales ?? const []);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    return AppScope(
      model: model,
      child: ListenableBuilder(
        listenable: model.settings,
        builder: (context, _) {
          final s = model.settings.settings;
          final locale = resolveAppLocale(s.language, _systemLocales);
          model.screenLanguage = locale.languageCode;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            debugShowCheckedModeBanner: false,
            locale: locale,
            supportedLocales: appLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: switch (s.theme) {
              ThemeChoice.system => ThemeMode.system,
              ThemeChoice.light => ThemeMode.light,
              ThemeChoice.dark => ThemeMode.dark,
            },
            home: model.privacyAccepted
                ? const HomeScreen()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
