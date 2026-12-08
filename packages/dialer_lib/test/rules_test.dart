// Mechanical checks of rules the code must keep: the translations match,
// time is read in one place, and the version is the same everywhere.
import 'dart:convert';
import 'dart:io';

import 'package:dialer_lib/dialer_lib.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _arb(String lang) =>
    (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map)
        .cast<String, Object?>();

Set<String> _placeholders(String text) =>
    RegExp(r'\{(\w+)[,}]').allMatches(text).map((m) => m.group(1)!).toSet();

void main() {
  group('translations', () {
    final en = _arb('en');
    final keys = en.keys.where((k) => !k.startsWith('@')).toSet();

    for (final lang in ['fa', 'ar']) {
      test('$lang has every key, and only those', () {
        final other = _arb(lang);
        final otherKeys = other.keys.where((k) => !k.startsWith('@')).toSet();
        expect(otherKeys.difference(keys), isEmpty, reason: 'extra');
        expect(keys.difference(otherKeys), isEmpty, reason: 'missing');
      });

      test('$lang keeps every placeholder', () {
        final other = _arb(lang);
        for (final k in keys) {
          final text = other[k] as String?;
          if (text == null) continue;
          expect(
            _placeholders(text).containsAll(_placeholders(en[k]! as String)),
            isTrue,
            reason: k,
          );
        }
      });
    }

    test('Persian uses Persian letters (ی ک), not Arabic (ي ك)', () {
      final fa = _arb('fa');
      // The language names are written in their own script on purpose.
      const ownScript = {'languageArabic'};
      for (final k in keys.difference(ownScript)) {
        final text = fa[k]! as String;
        expect(text.contains('ي') || text.contains('ك'), isFalse, reason: k);
      }
    });

    test('Arabic uses Arabic letters (ي ك), not Persian (ی ک)', () {
      final ar = _arb('ar');
      // The language names are written in their own script on purpose.
      const ownScript = {'languagePersian'};
      for (final k in keys.difference(ownScript)) {
        final text = ar[k]! as String;
        expect(text.contains('ی') || text.contains('ک'), isFalse, reason: k);
      }
    });

    test('Arabic plurals have the forms Arabic needs', () {
      final ar = _arb('ar');
      for (final k in keys) {
        final text = ar[k]! as String;
        if (!text.contains('plural,')) continue;
        for (final form in ['=0', '=1', '=2', 'few', 'many', 'other']) {
          expect(text.contains('$form{'), isTrue, reason: '$k: $form');
        }
      }
    });

    test('no text is left empty', () {
      for (final lang in ['en', 'fa', 'ar']) {
        final m = _arb(lang);
        for (final k in keys) {
          expect((m[k]! as String).trim(), isNotEmpty, reason: '$lang $k');
        }
      }
    });
  });

  test('only SystemClock reads the clock', () {
    final roots = ['lib', '../dialer_core/lib', '../../app/lib'];
    final offenders = <String>[];
    for (final root in roots) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart') ||
            f.path.contains(
              '${Platform.pathSeparator}gen${Platform.pathSeparator}',
            )) {
          continue;
        }
        final lines = f.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (!lines[i].contains('DateTime.now(')) continue;
          final allowed =
              f.path.endsWith('services.dart') &&
              lines[i].contains('nowUtc() => DateTime.now()');
          if (!allowed) offenders.add('${f.path}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('the version shown is the app version', () {
    final pubspec = File('../../app/pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([\d.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(AppInfo.version, version);
  });
}
