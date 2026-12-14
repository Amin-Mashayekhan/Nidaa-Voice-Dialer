import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';
import 'package:dialer_lib/src/screens/about_screen.dart';
import 'package:dialer_lib/src/screens/home_screen.dart';
import 'package:dialer_lib/src/screens/onboarding_screen.dart';
import 'package:dialer_lib/src/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  Harness h, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(DialerApp(model: h.model));
  await tester.pumpAndSettle();
}

void main() {
  test('the language follows the system when the app has it', () {
    expect(
      resolveAppLocale(AppLanguage.system, const [Locale('fa', 'IR')]),
      const Locale('fa'),
    );
    expect(
      resolveAppLocale(AppLanguage.system, const [
        Locale('de'),
        Locale('ar', 'EG'),
      ]),
      const Locale('ar'),
    );
    expect(
      resolveAppLocale(AppLanguage.system, const [Locale('de')]),
      const Locale('en'),
    );
    expect(
      resolveAppLocale(AppLanguage.fa, const [Locale('en')]),
      const Locale('fa'),
    );
  });

  testWidgets('first run: three pages, then the main screen', (tester) async {
    final h = Harness();
    await h.model.load();
    await _pumpApp(tester, h);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(h.fakes.addressBook.loads, 0);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.text('Agree and continue'), findsOneWidget);
    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(h.fakes.addressBook.loads, 1);
  });

  testWidgets('type a name, tap it, the call is placed', (tester) async {
    final h = Harness();
    await h.startAccepted();
    await _pumpApp(tester, h);
    await tester.enterText(find.byType(TextField), 'john');
    await tester.pumpAndSettle();
    expect(find.text('John Carter'), findsOneWidget);
    await tester.tap(find.text('John Carter'));
    await tester.pumpAndSettle();
    expect(h.fakes.calls.placed.single.number, '+1 415 555 0101');
    // Back to the start, with the field emptied.
    expect(find.text('Who do you want to call?'), findsOneWidget);
  });

  testWidgets('right to left in Persian and Arabic, numbers left to right', (
    tester,
  ) async {
    final h = Harness();
    await h.startAccepted();
    h.model.settings.setLanguage(AppLanguage.fa);
    await _pumpApp(tester, h);
    expect(
      Directionality.of(tester.element(find.byType(HomeScreen))),
      TextDirection.rtl,
    );
    await tester.enterText(find.byType(TextField), 'علی');
    await tester.pumpAndSettle();
    final number = find.text('0912 111 2233');
    expect(number, findsOneWidget);
    expect(Directionality.of(tester.element(number)), TextDirection.ltr);
  });

  // Every main screen, in every language, small and large, with normal and
  // very large text: nothing may overflow (an overflow fails the test).
  for (final lang in AppLanguage.values.where((l) => l != AppLanguage.system)) {
    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 2.0),
      (const Size(412, 915), 1.3),
      (const Size(1280, 800), 1.0),
    ]) {
      testWidgets(
        'layout: ${lang.name} ${size.width.toInt()}x${size.height.toInt()} text x$scale',
        (tester) async {
          // Onboarding.
          final first = Harness();
          await first.model.load();
          first.model.settings.setLanguage(lang);
          await _pumpApp(tester, first, size: size, textScale: scale);
          for (var i = 0; i < 2; i++) {
            await tester.tap(find.byType(FilledButton));
            await tester.pumpAndSettle();
          }

          // Main screen with results, then the number choice.
          final h = Harness();
          await h.startAccepted();
          h.model.settings
            ..setLanguage(lang)
            ..enableSystemSpeech();
          await _pumpApp(tester, h, size: size, textScale: scale);
          expect(find.byType(HomeScreen), findsOneWidget);
          await tester.enterText(find.byType(TextField), 'سارا');
          await tester.pumpAndSettle();
          h.model.dialer.send(const ContactTapped('k-sara'));
          await tester.pumpAndSettle();
          expect(h.model.dialer.state.phase, isA<ChoosingNumber>());

          // Settings.
          h.model.dialer.send(const BackPressed());
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.settings_outlined));
          await tester.pumpAndSettle();
          expect(find.byType(SettingsScreen), findsOneWidget);

          // About, scrolled to the end step by step so every card is laid
          // out (contact and support details, long addresses).
          await tester.scrollUntilVisible(
            find.byIcon(Icons.info_outline),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(find.byIcon(Icons.info_outline));
          await tester.pumpAndSettle();
          expect(find.byType(AboutScreen), findsOneWidget);
          // The page's own list. With large text on a small screen it is
          // long: up to 20,000 pixels are allowed.
          await tester.scrollUntilVisible(
            find.byIcon(Icons.description_outlined),
            200,
            maxScrolls: 100,
            scrollable: find
                .descendant(
                  of: find.byType(AboutScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
        },
      );
    }
  }

  testWidgets('desktop without contacts shows the file import', (tester) async {
    final h = Harness(capabilities: PlatformCapabilities.desktop);
    await h.startAccepted();
    await _pumpApp(tester, h);
    expect(find.text('Open contacts file'), findsOneWidget);
    // No microphone where there is no speech service.
    expect(find.byIcon(Icons.mic), findsNothing);
  });
}
