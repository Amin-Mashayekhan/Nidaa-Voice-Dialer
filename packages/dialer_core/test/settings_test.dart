import 'dart:io';

import 'package:dialer_core/dialer_core.dart';
import 'package:test/test.dart';

void main() {
  group('AppSettings', () {
    test('every field survives a round trip', () {
      final s = AppSettings(
        language: AppLanguage.fa,
        theme: ThemeChoice.dark,
        speech: SpeechChoice.system,
        speechLanguage: SpeechLanguage.ar,
        privacyNoticeAccepted: 1,
        privacyNoticeAcceptedAtUtc: DateTime.utc(2026, 12, 8, 10, 30),
        speechNoticeAccepted: 1,
        addressBookPath: '/home/u/contacts.vcf',
      );
      expect(AppSettingsCodec.decode(AppSettingsCodec.encode(s)), s);
      expect(
        AppSettingsCodec.decode(AppSettingsCodec.encode(const AppSettings())),
        const AppSettings(),
      );
    });

    test(
      'a file of version 1, as the first release writes it, still reads',
      () {
        final text = File('test/fixtures/settings_v1.json').readAsStringSync();
        final s = AppSettingsCodec.decode(text);
        expect(s.language, AppLanguage.ar);
        expect(s.privacyAccepted, isTrue);
        expect(s.systemSpeechAllowed, isFalse);
      },
    );

    test('bad values fall back to defaults; unknown fields are ignored', () {
      final s = AppSettingsCodec.decode(
        '{"formatVersion":1,"language":"klingon","theme":7,"speech":"system",'
        '"privacyNoticeAccepted":-3,"extra":true,"addressBookPath":""}',
      );
      expect(s.language, AppLanguage.system);
      expect(s.theme, ThemeChoice.system);
      expect(s.speech, SpeechChoice.system);
      expect(s.privacyNoticeAccepted, 0);
      expect(s.addressBookPath, isNull);
    });

    test('damage and a newer format are refused, not guessed at', () {
      for (final bad in [
        '',
        'nonsense',
        '[]',
        '{}',
        '{"formatVersion":"1"}',
        '{"formatVersion":2}',
      ]) {
        expect(
          () => AppSettingsCodec.decode(bad),
          throwsA(isA<UnreadableDocument>()),
          reason: bad,
        );
      }
    });

    test('the system recogniser needs both the choice and the notice', () {
      const chosen = AppSettings(speech: SpeechChoice.system);
      expect(chosen.systemSpeechAllowed, isFalse);
      expect(
        chosen
            .copyWith(speechNoticeAccepted: currentSpeechNoticeVersion)
            .systemSpeechAllowed,
        isTrue,
      );
    });

    test('a raised notice version asks again', () {
      const s = AppSettings(
        // Equal to the default while the current version is 1; stays
        // meaningful when it is raised.
        // ignore: avoid_redundant_argument_values
        privacyNoticeAccepted: currentPrivacyNoticeVersion - 1,
      );
      expect(s.privacyAccepted, isFalse);
    });

    test('the address book path can be cleared', () {
      const s = AppSettings(addressBookPath: '/x.vcf');
      expect(s.copyWith(clearAddressBookPath: true).addressBookPath, isNull);
      expect(s.copyWith().addressBookPath, '/x.vcf');
    });
  });

  group('CallMemory', () {
    test('counts calls and round-trips', () {
      final m = CallMemory().withCall('a').withCall('a').withCall('b');
      expect(m.counts, {'a': 2, 'b': 1});
      expect(CallMemoryCodec.decode(CallMemoryCodec.encode(m)), m);
    });

    test('keeps only so many contacts, never the one just called', () {
      var m = CallMemory({
        for (var i = 0; i < maxRememberedContacts; i++) 'k$i': 2,
      });
      m = m.withCall('new');
      expect(m.counts.length, maxRememberedContacts);
      expect(m.counts['new'], 1);
    });

    test('ignores bad entries', () {
      final m = CallMemoryCodec.decode(
        '{"formatVersion":1,"counts":{"a":0,"b":"x","":3,"c":4}}',
      );
      expect(m.counts, {'c': 4});
    });
  });
}
