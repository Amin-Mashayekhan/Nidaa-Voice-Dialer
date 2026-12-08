import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

/// Lets queued microtasks and zero-time futures run.
Future<void> settle() => Future<void>.delayed(Duration.zero);

Future<void> settleMany([int times = 10]) async {
  for (var i = 0; i < times; i++) {
    await settle();
  }
}

void main() {
  group('start-up', () {
    test('nothing is read before the privacy notice is accepted', () async {
      final h = Harness();
      await h.model.load();
      expect(h.model.addressBook.status, AddressBookStatus.notStarted);
      expect(h.fakes.addressBook.loads, 0);
      expect(h.fakes.permissions.requested, isEmpty);
    });

    test('accepting reads the contacts and saves the acceptance', () async {
      final h = Harness();
      await h.startAccepted();
      await settleMany();
      expect(h.model.addressBook.status, AddressBookStatus.ready);
      expect(h.model.addressBook.count, 5);
      await h.model.settings.flush();
      final saved = AppSettingsCodec.decode(
        h.fakes.documents.documents['settings']!,
      );
      expect(saved.privacyAccepted, isTrue);
      expect(saved.privacyNoticeAcceptedAtUtc, h.fakes.clock.now);
    });

    test('a missing contacts permission is asked only on the button', () async {
      final h = Harness();
      h.fakes.permissions.states[AppPermission.contacts] =
          PermissionState.denied;
      await h.startAccepted();
      expect(h.model.addressBook.status, AddressBookStatus.needsPermission);
      expect(h.fakes.permissions.requested, isEmpty);
      await h.model.addressBook.requestPermission();
      expect(h.fakes.permissions.requested, [AppPermission.contacts]);
      expect(h.model.addressBook.status, AddressBookStatus.ready);
    });

    test('a permission taken away while away drops the contacts', () async {
      final h = Harness();
      await h.startAccepted();
      expect(h.model.addressBook.isReady, isTrue);
      h.fakes.permissions.states[AppPermission.contacts] =
          PermissionState.deniedForever;
      await h.model.addressBook.onResume();
      expect(h.model.addressBook.status, AddressBookStatus.deniedForever);
      expect(h.model.addressBook.count, 0);
      expect(h.fakes.addressBook.observed, isFalse);
    });

    test(
      'a damaged settings file is set aside and defaults are used',
      () async {
        final h = Harness();
        h.fakes.documents.documents['settings'] = '{not json';
        await h.model.load();
        expect(h.model.settings.damagedOnLoad, isTrue);
        expect(h.model.settings.settings, const AppSettings());
        expect(h.fakes.documents.setAsideDocuments, contains('settings'));
      },
    );

    test('a failed write is reported and the setting still applies', () async {
      final h = Harness();
      await h.model.load();
      h.fakes.documents.failWrites = true;
      h.model.settings.setTheme(ThemeChoice.dark);
      await h.model.settings.flush();
      expect(h.model.settings.writeFailed, isTrue);
      expect(h.model.settings.settings.theme, ThemeChoice.dark);
    });
  });

  group('address book changes', () {
    test('a burst of changes is read once, after the pause', () {
      fakeAsync((async) {
        final h = Harness();
        unawaited(h.startAccepted());
        async.flushMicrotasks();
        final before = h.fakes.addressBook.loads;
        h.fakes.addressBook
          ..replace(sampleContacts().take(2).toList())
          ..replace(sampleContacts().take(3).toList())
          ..replace(sampleContacts().take(4).toList());
        async
          ..elapse(const Duration(milliseconds: 599))
          ..flushMicrotasks();
        expect(h.fakes.addressBook.loads, before);
        async
          ..elapse(const Duration(milliseconds: 2))
          ..flushMicrotasks();
        expect(h.fakes.addressBook.loads, before + 1);
        expect(h.model.addressBook.count, 4);
      });
    });
  });

  group('contacts file', () {
    const vcf =
        'BEGIN:VCARD\r\nVERSION:3.0\r\nFN:Layla Haddad\r\nTEL;TYPE=CELL:+961 3 123 456\r\nEND:VCARD\r\n'
        'BEGIN:VCARD\r\nVERSION:3.0\r\nFN:No Number\r\nEND:VCARD\r\n';

    test(
      'desktop: an opened file is read and remembered by path only',
      () async {
        final h = Harness(capabilities: PlatformCapabilities.desktop);
        await h.startAccepted();
        expect(h.model.addressBook.status, AddressBookStatus.needsFile);
        h.fakes.filePicker.next = const PickedFile(
          text: vcf,
          path: '/home/a/c.vcf',
          name: 'c.vcf',
        );
        final report = await h.model.addressBook.openFile();
        expect(report!.loaded, 1);
        expect(report.skipped, 1);
        expect(h.model.addressBook.isReady, isTrue);
        await h.model.settings.flush();
        final saved = h.fakes.documents.documents['settings']!;
        expect(saved, contains('/home/a/c.vcf'));
        expect(saved, isNot(contains('Layla')));
        expect(saved, isNot(contains('123 456')));
      },
    );

    test('desktop: the remembered file is read at the next start', () async {
      final first = Harness(capabilities: PlatformCapabilities.desktop);
      await first.startAccepted();
      first.fakes.filePicker.next = const PickedFile(
        text: vcf,
        path: '/c.vcf',
        name: 'c.vcf',
      );
      await first.model.addressBook.openFile();
      await first.model.settings.flush();

      final second = Harness(capabilities: PlatformCapabilities.desktop);
      second.fakes.documents.documents.addAll(first.fakes.documents.documents);
      second.fakes.filePicker.files['/c.vcf'] = vcf;
      await second.model.load();
      expect(second.model.addressBook.isReady, isTrue);
      expect(second.model.addressBook.count, 1);
    });

    test('desktop: a remembered file that is gone says so', () async {
      final h = Harness(capabilities: PlatformCapabilities.desktop);
      h.fakes.documents.documents['settings'] = AppSettingsCodec.encode(
        const AppSettings(
          privacyNoticeAccepted: 1,
          addressBookPath: '/gone.vcf',
        ),
      );
      await h.model.load();
      expect(h.model.addressBook.status, AddressBookStatus.fileMissing);
    });

    test('browser: the file is not remembered', () async {
      final h = Harness(capabilities: PlatformCapabilities.browser);
      await h.startAccepted();
      h.fakes.filePicker.next = const PickedFile(text: vcf, name: 'c.vcf');
      await h.model.addressBook.openFile();
      await h.model.settings.flush();
      expect(h.model.settings.settings.addressBookPath, isNull);
    });

    test('no chooser: the caller is told so', () async {
      final h = Harness(capabilities: PlatformCapabilities.desktop);
      await h.startAccepted();
      h.fakes.filePicker.unavailable = true;
      expect(
        h.model.addressBook.openFile,
        throwsA(isA<FilePickerUnavailable>()),
      );
    });
  });

  group('dialer', () {
    Future<Harness> ready({
      PlatformCapabilities caps = PlatformCapabilities.android,
    }) async {
      final h = Harness(capabilities: caps);
      await h.startAccepted();
      h.model.settings.enableSystemSpeech();
      return h;
    }

    test('speech is off until its notice is accepted', () async {
      final h = Harness();
      await h.startAccepted();
      expect(await h.model.dialer.micPressed(), MicAnswer.needsSpeechNotice);
      expect(h.fakes.speech.languagesHeard, isEmpty);
    });

    test('say a name, tap it, the call is placed and remembered', () async {
      final h = await ready();
      h.fakes.speech.script = [
        const SpeechStarted(),
        SpeechFinal(const ['علی رضایی']),
      ];
      expect(await h.model.dialer.micPressed(), MicAnswer.started);
      await settleMany();
      final phase = h.model.dialer.state.phase;
      expect(phase, isA<ShowingResults>());
      expect(
        (phase as ShowingResults).result.matches.first.contact.key,
        'k-ali',
      );
      // Nothing is called without a tap.
      expect(h.fakes.calls.placed, isEmpty);

      h.model.dialer.send(const ContactTapped('k-ali'));
      await settleMany();
      expect(h.fakes.calls.placed.single.number, '0912 111 2233');
      expect(h.fakes.calls.placed.single.simId, 'sim1');
      expect(h.model.dialer.state.phase, isA<Idle>());
      await h.model.memory.flush();
      expect(h.model.memory.counts['k-ali'], 1);
      expect(h.fakes.documents.documents['memory'], isNot(contains('0912')));
    });

    test(
      'the speech service never gets the contacts, only the language',
      () async {
        final h = await ready();
        h.model.screenLanguage = 'fa';
        await h.model.dialer.micPressed();
        await settleMany();
        expect(h.fakes.speech.languagesHeard, ['fa-IR']);
        h.model.settings.setSpeechLanguage(SpeechLanguage.ar);
        h.model.dialer.send(const BackPressed());
        await h.model.dialer.micPressed();
        await settleMany();
        expect(h.fakes.speech.languagesHeard.last, 'ar-SA');
      },
    );

    test('two numbers: the person chooses one', () async {
      final h = await ready();
      h.model.dialer.typed('سارا');
      await settleMany();
      h.model.dialer.send(const ContactTapped('k-sara'));
      await settleMany();
      expect(h.model.dialer.state.phase, isA<ChoosingNumber>());
      h.model.dialer.send(const NumberChosen(1));
      await settleMany();
      expect(h.fakes.calls.placed.single.number, '021 8888 7777');
    });

    test(
      'an emergency number goes to the dialer, never a direct call',
      () async {
        final h = await ready();
        h.model.dialer.typed('road');
        await settleMany();
        h.model.dialer.send(const ContactTapped('k-help'));
        await settleMany();
        expect(h.fakes.calls.placed, isEmpty);
        expect(h.fakes.calls.dialed, ['112']);
      },
    );

    test(
      'a contact changed since the list: no call, the list is redone',
      () async {
        final h = await ready();
        h.model.dialer.typed('john');
        await settleMany();
        h.fakes.addressBook.contacts = [
          for (final c in sampleContacts())
            if (c.key != 'k-john') c,
        ];
        h.model.dialer.send(const ContactTapped('k-john'));
        await settleMany();
        expect(h.fakes.calls.placed, isEmpty);
        expect(h.model.dialer.state.notice, DialerNotice.contactChanged);
      },
    );

    test(
      'without the call permission the number opens in the dialer',
      () async {
        final h = await ready();
        h.fakes.permissions
          ..states[AppPermission.phone] = PermissionState.denied
          ..answers[AppPermission.phone] = PermissionState.denied;
        h.model.dialer.typed('john');
        await settleMany();
        h.model.dialer.send(const ContactTapped('k-john'));
        await settleMany();
        expect(h.fakes.permissions.requested, contains(AppPermission.phone));
        expect(h.fakes.calls.placed, isEmpty);
        expect(h.fakes.calls.dialed, ['+1 415 555 0101']);
      },
    );

    test(
      'two SIMs: the person chooses, and the choice is checked again',
      () async {
        final h = await ready();
        h.fakes.sims.lookup = SimsKnown(const [
          SimCard(id: 'a', label: 'Work', slot: 1),
          SimCard(id: 'b', label: 'Home', slot: 2),
        ]);
        h.model.dialer.typed('john');
        await settleMany();
        h.model.dialer.send(const ContactTapped('k-john'));
        await settleMany();
        expect(h.model.dialer.state.phase, isA<ChoosingSim>());
        h.model.dialer.send(const SimChosen('b'));
        await settleMany();
        expect(h.fakes.calls.placed.single.simId, 'b');
        expect(h.fakes.sims.reads, 2);
      },
    );

    test('web and desktop hand the number to the system', () async {
      final h = await ready(caps: PlatformCapabilities.browser);
      h.fakes.filePicker.next = const PickedFile(
        text: 'BEGIN:VCARD\nFN:John Carter\nTEL:+14155550101\nEND:VCARD\n',
      );
      await h.model.addressBook.openFile();
      h.model.dialer.typed('john');
      await settleMany();
      final key = (h.model.dialer.state.phase as ShowingResults)
          .result
          .matches
          .first
          .contact
          .key;
      h.model.dialer.send(ContactTapped(key));
      await settleMany();
      expect(h.fakes.calls.placed, isEmpty);
      expect(h.fakes.calls.dialed, ['+14155550101']);
    });

    test('no dialer at all: the person is told', () async {
      final h = await ready(caps: PlatformCapabilities.browser);
      h.fakes.calls.dialerAvailable = false;
      h.fakes.filePicker.next = const PickedFile(
        text: 'BEGIN:VCARD\nFN:John Carter\nTEL:+14155550101\nEND:VCARD\n',
      );
      await h.model.addressBook.openFile();
      h.model.dialer.typed('john');
      await settleMany();
      final key = (h.model.dialer.state.phase as ShowingResults)
          .result
          .matches
          .first
          .contact
          .key;
      h.model.dialer.send(ContactTapped(key));
      await settleMany();
      expect(h.model.dialer.controllerNotice, ControllerNotice.dialerMissing);
    });

    test('leaving the app closes the microphone', () async {
      final h = await ready();
      h.fakes.speech.script = [const SpeechStarted()];
      await h.model.dialer.micPressed();
      await settleMany();
      expect(h.fakes.speech.isListening, isTrue);
      h.model.dialer.appPaused();
      await settleMany();
      expect(h.fakes.speech.isListening, isFalse);
      expect(h.model.dialer.state.phase, isA<Idle>());
    });

    test('typing while listening stops listening', () async {
      final h = await ready();
      h.fakes.speech.script = [const SpeechStarted()];
      await h.model.dialer.micPressed();
      await settleMany();
      h.model.dialer.typed('jo');
      await settleMany();
      expect(h.fakes.speech.isListening, isFalse);
      expect(h.model.dialer.state.phase, isA<ShowingResults>());
    });

    test('a busy recogniser is tried once more, then reported', () {
      fakeAsync((async) {
        late Harness h;
        unawaited(ready().then((v) => h = v));
        async.flushMicrotasks();
        h.fakes.speech.script = [const SpeechFailed(ListenFailure.busy)];
        unawaited(h.model.dialer.micPressed());
        async.flushMicrotasks();
        expect(h.fakes.speech.languagesHeard, hasLength(1));
        expect(h.model.dialer.state.phase, isA<Listening>());
        async
          ..elapse(const Duration(milliseconds: 700))
          ..flushMicrotasks();
        expect(h.fakes.speech.languagesHeard, hasLength(2));
        final phase = h.model.dialer.state.phase;
        expect(phase, isA<ListenError>());
        expect((phase as ListenError).failure, ListenFailure.busy);
      });
    });

    test(
      'a microphone refused for good is reported, not asked again',
      () async {
        final h = await ready();
        h.fakes.permissions.states[AppPermission.microphone] =
            PermissionState.deniedForever;
        expect(
          await h.model.dialer.micPressed(),
          MicAnswer.microphoneDeniedForever,
        );
        expect(h.fakes.permissions.requested, isEmpty);
      },
    );
  });

  group('diagnostics', () {
    test('the report holds no names, numbers, queries or paths', () async {
      final h = Harness(capabilities: PlatformCapabilities.desktop);
      await h.startAccepted();
      h.fakes.filePicker.next = const PickedFile(
        text: 'BEGIN:VCARD\nFN:Secret Person\nTEL:+15550001111\nEND:VCARD\n',
        path: '/home/someone/private.vcf',
      );
      await h.model.addressBook.openFile();
      h.model.dialer.typed('secret');
      await settleMany();
      final report = h.model.diagnostics();
      for (final private in [
        'Secret',
        'secret',
        '5550001111',
        'private.vcf',
        'someone',
      ]) {
        expect(report, isNot(contains(private)), reason: private);
      }
      expect(report, contains(AppInfo.version));
    });
  });
}
