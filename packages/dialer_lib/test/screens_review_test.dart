// Screen behaviour found in review: one test per defect, each seen failing
// before its fix. The layout sweep is in screens_sweep_test.dart.
import 'dart:async';
import 'dart:io';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';
import 'package:dialer_lib/fakes.dart';
import 'package:dialer_lib/src/screens/contacts_file.dart';
import 'package:dialer_lib/src/screens/home_screen.dart';
import 'package:dialer_lib/src/screens/onboarding_screen.dart';
import 'package:dialer_lib/src/screens/privacy_screen.dart';
import 'package:dialer_lib/src/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Future<void> _pump(
  WidgetTester tester,
  AppModel model, {
  Size size = const Size(412, 915),
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(DialerApp(model: model));
  await tester.pumpAndSettle();
}

/// A model on [fakes] with some services replaced.
AppModel _modelWith(
  FakeServices fakes, {
  PermissionGate? permissions,
  ContactsFilePicker? filePicker,
}) {
  final caps = fakes.capabilities;
  return AppModel(
    services: PlatformServices(
      capabilities: caps,
      speech: fakes.speech,
      permissions: permissions ?? fakes.permissions,
      addressBook: caps.readsAddressBook ? fakes.addressBook : null,
      filePicker: caps.opensContactsFile
          ? (filePicker ?? fakes.filePicker)
          : null,
      sims: fakes.sims,
      calls: fakes.calls,
      documents: fakes.documents,
      clock: fakes.clock,
      platformLabel: 'fake',
    ),
    worker: InlineMatchWorker(),
  );
}

/// The microphone permission is not given yet, and the system's question
/// stays open until the test answers it.
class _SlowMicrophoneGate implements PermissionGate {
  final answer = Completer<PermissionState>();
  int requests = 0;

  @override
  Future<PermissionState> status(AppPermission permission) async =>
      permission == AppPermission.microphone
      ? PermissionState.denied
      : PermissionState.granted;

  @override
  Future<PermissionState> request(AppPermission permission) {
    requests++;
    return answer.future;
  }

  @override
  Future<void> openAppSettings() async {}
}

/// Answers "what is the state" only when the test says so.
class _SlowStatusGate implements PermissionGate {
  final answer = Completer<void>();

  @override
  Future<PermissionState> status(AppPermission permission) async {
    if (permission != AppPermission.contacts) await answer.future;
    return PermissionState.granted;
  }

  @override
  Future<PermissionState> request(AppPermission permission) async =>
      PermissionState.granted;

  @override
  Future<void> openAppSettings() async {}
}

/// A desktop with no file chooser, and a file that cannot be read.
class _UnreadableFiles implements ContactsFilePicker {
  @override
  Future<PickedFile?> pick() async => throw const FilePickerUnavailable();

  @override
  Future<String?> read(String path) async =>
      throw const FileSystemException('Access is denied');
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  testWidgets('a screen reader can press the microphone button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final h = Harness();
    await h.startAccepted();
    h.model.settings.enableSystemSpeech();
    h.fakes.speech.script = [const SpeechStarted()];
    await _pump(tester, h.model);

    final node = tester.getSemantics(find.bySemanticsLabel('Speak a name'));
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.flagsCollection.isButton, isTrue);

    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(h.model.dialer.state.phase, isA<Listening>());
    expect(find.bySemanticsLabel('Stop listening'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('speaking replaces what was typed: the field empties', (
    tester,
  ) async {
    final h = Harness();
    await h.startAccepted();
    h.model.settings.enableSystemSpeech();
    h.fakes.speech.script = [const SpeechStarted()];
    await _pump(tester, h.model);

    await tester.enterText(find.byType(TextField), 'john');
    await tester.pumpAndSettle();
    expect(find.text('John Carter'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpAndSettle();
    expect(h.model.dialer.state.phase, isA<Listening>());
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );

    h.fakes.speech.emit(SpeechFinal(const ['علی']));
    await tester.pumpAndSettle();
    expect(find.text('علی رضایی'), findsOneWidget);
    expect(find.text('john'), findsNothing);
  });

  testWidgets('a double tap on "continue" cannot agree to the notice', (
    tester,
  ) async {
    final h = Harness();
    await h.model.load();
    await _pump(tester, h.model);

    // Three taps faster than a page turns.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(h.model.privacyAccepted, isFalse);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(h.fakes.addressBook.loads, 0);

    // One tap at a time still goes through.
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a double tap cannot agree when animations are off either', (
    tester,
  ) async {
    final h = Harness();
    await h.model.load();
    await _pump(tester, h.model, reduceMotion: true);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pump(const Duration(seconds: 1));
    expect(h.model.privacyAccepted, isFalse);
    expect(find.text('Step 2 of 3'), findsOneWidget);
  });

  testWidgets('two quick taps on the microphone ask for it once', (
    tester,
  ) async {
    final fakes = FakeServices(contacts: sampleContacts());
    final gate = _SlowMicrophoneGate();
    final model = _modelWith(fakes, permissions: gate);
    await model.load();
    await model.acceptPrivacy();
    model.settings.enableSystemSpeech();
    fakes.speech.script = [const SpeechStarted()];
    await _pump(tester, model);

    await tester.tap(find.byIcon(Icons.mic));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.mic));
    await tester.pump();
    expect(gate.requests, 1);
    // No message about a refusal while the system's question is open.
    expect(find.byType(SnackBar), findsNothing);

    gate.answer.complete(PermissionState.granted);
    await tester.pumpAndSettle();
    expect(model.dialer.state.phase, isA<Listening>());
  });

  testWidgets('a typed path that cannot be read gives a message', (
    tester,
  ) async {
    final fakes = FakeServices(capabilities: PlatformCapabilities.desktop);
    final model = _modelWith(fakes, filePicker: _UnreadableFiles());
    await model.load();
    await model.acceptPrivacy();
    await _pump(tester, model);

    await tester.tap(find.text('Open contacts file'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), r'C:\locked\contacts.vcf');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('This file could not be opened.'), findsOneWidget);
  });

  testWidgets('the privacy notice on a computer is about a computer', (
    tester,
  ) async {
    final h = Harness(capabilities: PlatformCapabilities.desktop);
    await h.startAccepted();
    await _pump(tester, h.model);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy notice'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyScreen), findsOneWidget);

    // Not the web's network text, and no speech service that is not there.
    expect(find.textContaining('web version'), findsNothing);
    expect(find.textContaining('makes no network connections'), findsOneWidget);
    expect(find.textContaining('goes to the speech service'), findsNothing);
    expect(find.textContaining('never uses the microphone'), findsOneWidget);
  });

  testWidgets('the privacy notice on the web and on Android', (tester) async {
    for (final (caps, network) in [
      (PlatformCapabilities.browser, 'web version'),
      (PlatformCapabilities.android, 'no internet permission'),
    ]) {
      final h = Harness(capabilities: caps);
      await h.model.load();
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, h.model);
      // From the last page of the introduction, before agreeing.
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Read the full privacy notice'));
      await tester.pumpAndSettle();
      expect(find.textContaining(network), findsOneWidget);
      expect(find.textContaining('goes to the speech service'), findsOneWidget);
      expect(h.model.privacyAccepted, isFalse);
    }
  });

  testWidgets('no unfilled owner placeholder is shown to the person', (
    tester,
  ) async {
    for (final lang in [AppLanguage.en, AppLanguage.fa, AppLanguage.ar]) {
      final h = Harness();
      await h.startAccepted();
      h.model.settings.setLanguage(lang);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, h.model);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.privacy_tip_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyScreen), findsOneWidget);
      // To the end of the notice, where the contact line is.
      await tester.drag(find.byType(ListView), const Offset(0, -20000));
      await tester.pumpAndSettle();
      expect(find.textContaining('OWNER'), findsNothing, reason: lang.name);
    }
  });

  testWidgets('in the call steps the search field and microphone rest', (
    tester,
  ) async {
    final h = Harness();
    await h.startAccepted();
    h.model.settings.enableSystemSpeech();
    await _pump(tester, h.model);

    await tester.enterText(find.byType(TextField), 'سارا');
    await tester.pumpAndSettle();
    await tester.tap(find.text('سارا محمدی'));
    await tester.pumpAndSettle();
    expect(h.model.dialer.state.phase, isA<ChoosingNumber>());
    // Typing would be dropped by the flow, and the microphone would do
    // nothing: neither is offered.
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    expect(find.byTooltip('Clear'), findsNothing);
    expect(find.byIcon(Icons.mic), findsNothing);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(h.model.dialer.state.phase, isA<ShowingResults>());
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isFalse);
    expect(find.byTooltip('Clear'), findsOneWidget);
    expect(find.byIcon(Icons.mic), findsOneWidget);
  });

  testWidgets('after a failed call a new search can start', (tester) async {
    final h = Harness();
    await h.startAccepted();
    h.model.settings.enableSystemSpeech();
    h.fakes.calls.outcome = CallOutcome.failed;
    await _pump(tester, h.model);
    await tester.enterText(find.byType(TextField), 'john');
    await tester.pumpAndSettle();
    await tester.tap(find.text('John Carter'));
    await tester.pumpAndSettle();
    expect(h.model.dialer.state.phase, isA<CallFailed>());
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isFalse);
    expect(find.byIcon(Icons.mic), findsOneWidget);
  });

  testWidgets('where there is no speech, the introduction says "type"', (
    tester,
  ) async {
    final h = Harness(capabilities: PlatformCapabilities.desktop);
    await h.model.load();
    await _pump(tester, h.model);
    expect(find.textContaining('microphone'), findsNothing);
    expect(find.textContaining('Say a name'), findsNothing);
    expect(find.textContaining('Type a few letters'), findsOneWidget);

    final phone = Harness();
    await phone.model.load();
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, phone.model);
    expect(find.textContaining('Tap the microphone'), findsOneWidget);
  });

  testWidgets('settings say so when no speech service exists here', (
    tester,
  ) async {
    final h = Harness(capabilities: PlatformCapabilities.browser);
    h.fakes.speech.availabilityAnswer = SpeechAvailability.unavailable;
    await h.startAccepted();
    await _pump(tester, h.model);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('No speech service is available here.'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('settings offer speech where the service exists', (tester) async {
    final h = Harness(capabilities: PlatformCapabilities.browser);
    await h.startAccepted();
    await _pump(tester, h.model);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No speech service is available here.'), findsNothing);
    expect(find.byType(Switch), findsOneWidget);
  });

  testWidgets('a permission is not called "not allowed" before it is known', (
    tester,
  ) async {
    final fakes = FakeServices(contacts: sampleContacts());
    final gate = _SlowStatusGate();
    final model = _modelWith(fakes, permissions: gate);
    await model.load();
    await model.acceptPrivacy();
    await _pump(tester, model);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Permissions'), findsOneWidget);
    expect(find.text('Not allowed'), findsNothing);
    gate.answer.complete();
    await tester.pumpAndSettle();
    expect(find.text('Allowed'), findsNWidgets(3));
  });

  testWidgets('the listening button and the star can be seen (3:1)', (
    tester,
  ) async {
    for (final choice in [ThemeChoice.light, ThemeChoice.dark]) {
      final h = Harness();
      await h.startAccepted();
      h.model.settings.setTheme(choice);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, h.model);
      await tester.enterText(find.byType(TextField), 'سارا');
      await tester.pumpAndSettle();
      final star = find.byIcon(Icons.star);
      final scheme = Theme.of(tester.element(star)).colorScheme;
      expect(scheme.brightness.name, choice.name);
      expect(
        _contrast(tester.widget<Icon>(star).color!, scheme.surface),
        greaterThanOrEqualTo(3),
        reason: '${choice.name}: favourite star',
      );
      // The stop icon on the listening button, the microphone on the idle one.
      expect(
        _contrast(scheme.onTertiary, scheme.tertiary),
        greaterThanOrEqualTo(3),
        reason: '${choice.name}: stop icon',
      );
      expect(
        _contrast(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(3),
        reason: '${choice.name}: microphone icon',
      );
    }
  });

  testWidgets('larger text gets a wider column', (tester) async {
    final h = Harness();
    await h.startAccepted();
    await _pump(tester, h.model, size: const Size(1600, 900), textScale: 2);
    final field = tester.getSize(find.byType(TextField));
    // 600 at normal text, so 1200 at twice the size, less the margins.
    expect(field.width, greaterThan(1000));
  });

  test('an import is told in whole sentences', () {
    for (final code in ['en', 'fa', 'ar']) {
      final l10n = lookupAppLocalizations(Locale(code));
      final text = importReportText(
        l10n,
        const ImportReport(loaded: 5, skipped: 2, truncated: false),
      );
      expect(text, contains('. '), reason: '$code: $text');
      expect(text.trim(), endsWith('.'), reason: '$code: $text');
    }
  });

  testWidgets('the bundled font comes with its licence text', (tester) async {
    // The licences page reads this file from the bundle; it is in the
    // bundle only when the pubspec lists it.
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    expect(text, contains('SIL OPEN FONT LICENSE'));
    final bootstrap = File('lib/src/app/bootstrap.dart').readAsStringSync();
    expect(bootstrap, contains("'packages/dialer_lib/assets/fonts/OFL.txt'"));
  });
}
