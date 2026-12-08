// The acceptance and speed tests print their numbers for the record.
// ignore_for_file: avoid_print

import 'package:dialer_core/dialer_core.dart';
import 'package:test/test.dart';

import 'support/reference_data.dart';

Contact _c(
  String key,
  String name, {
  bool starred = false,
  List<String> alt = const [],
}) => Contact(
  key: key,
  name: name,
  altNames: alt,
  starred: starred,
  phones: [PhoneEntry(number: '+999 000 ${key.hashCode % 10000}')],
);

List<String> _keys(MatchResult r) => [for (final m in r.matches) m.contact.key];

void main() {
  group('matchContacts', () {
    final index = ContactIndex.build([
      _c('1', 'علی رضایی'),
      _c('2', 'Ali Karimi'),
      _c('3', 'حسن احمدی'),
      _c('4', 'حسین احمدی'),
      _c('5', 'مامان'),
      _c('6', 'عبدالله'),
      _c('7', 'دکتر زینب یوسفی'),
      _c('8', 'Sara', alt: ['سارا']),
    ]);

    test('finds a name said in the other script', () {
      expect(_keys(matchContacts(index, ['Ali Rezaei'])).first, '1');
      expect(_keys(matchContacts(index, ['علی کریمی'])).first, '2');
    });

    test('tells حسن from حسین', () {
      expect(_keys(matchContacts(index, ['حسین احمدی'])).first, '4');
      expect(_keys(matchContacts(index, ['حسن احمدی'])).first, '3');
    });

    test('ignores command words and titles', () {
      expect(_keys(matchContacts(index, ['زنگ بزن به مامان'])).first, '5');
      expect(_keys(matchContacts(index, ['زینب یوسفی'])).first, '7');
      expect(_keys(matchContacts(index, ['خانم زینب یوسفی'])).first, '7');
    });

    test('a split or joined name still matches', () {
      expect(_keys(matchContacts(index, ['عبد الله'])).first, '6');
    });

    test('finds by another name of the contact', () {
      expect(_keys(matchContacts(index, ['سارا'])).first, '8');
    });

    test('later guesses count, a little less than the first', () {
      final r = matchContacts(index, ['xxxxxxxx', 'مامان']);
      expect(_keys(r).first, '5');
      expect(r.matches.first.score, lessThan(1));
      expect(r.heard, 'xxxxxxxx');
    });

    test('nothing alike gives no result', () {
      expect(matchContacts(index, ['بهروز']).isEmpty, isTrue);
      expect(matchContacts(index, ['']).isEmpty, isTrue);
      expect(matchContacts(index, []).isEmpty, isTrue);
      expect(matchContacts(ContactIndex.empty, ['علی']).isEmpty, isTrue);
    });

    test('typing a start of a word finds it', () {
      final r = matchContacts(index, ['عل'], typed: true);
      expect(_keys(r), contains('1'));
      expect(_keys(matchContacts(index, ['kar'], typed: true)), contains('2'));
    });

    test('at most eight results', () {
      final many = ContactIndex.build([
        for (var i = 0; i < 20; i++) _c('k$i', 'علی $i'),
      ]);
      expect(matchContacts(many, ['علی']).matches, hasLength(maxResults));
    });
  });

  group('ties', () {
    test('star, then calls from the app, then name, then key', () {
      final index = ContactIndex.build([
        _c('d', 'رضا'),
        _c('c', 'رضا'),
        _c('b', 'رضا', starred: true),
        _c('a', 'رضا'),
      ]);
      final r = matchContacts(index, ['رضا'], callCounts: {'d': 3});
      expect(_keys(r), ['b', 'd', 'a', 'c']);
    });

    test('two identical names are both shown', () {
      final index = ContactIndex.build([
        _c('x', 'علی محمدی'),
        _c('y', 'علی محمدی'),
      ]);
      expect(_keys(matchContacts(index, ['علی محمدی'])), ['x', 'y']);
    });
  });

  group('the index', () {
    test(
      'leaves out contacts without numbers or letters, and duplicate keys',
      () {
        final index = ContactIndex.build([
          Contact(key: 'a', name: 'X', phones: const []),
          Contact(
            key: 'b',
            name: '...',
            phones: const [PhoneEntry(number: '1')],
          ),
          Contact(
            key: 'c',
            name: 'Ok',
            phones: const [PhoneEntry(number: '1')],
          ),
          Contact(
            key: 'c',
            name: 'Again',
            phones: const [PhoneEntry(number: '2')],
          ),
        ]);
        expect(index.length, 1);
        expect(index.contactByKey('c')!.name, 'Ok');
        expect(index.contactByKey('a'), isNull);
      },
    );
  });

  group('the reference pairs (plan, 12: acceptance of the matcher)', () {
    test('meet the bars: top-5 >= 95%, top-1 >= 80%, none >= 90%', () {
      final index = ContactIndex.build(loadReferenceContacts());
      final pairs = loadReferencePairs();
      expect(index.length, greaterThanOrEqualTo(500));
      expect(pairs.length, greaterThanOrEqualTo(300));
      final score = scoreReference(index, pairs);
      // Printed so the numbers are in every CI log.
      print('reference pairs: $score');
      expect(
        score.top5Rate,
        greaterThanOrEqualTo(0.95),
        reason: score.misses.join('\n'),
      );
      expect(score.top1Rate, greaterThanOrEqualTo(0.80));
      expect(
        score.noneRate,
        greaterThanOrEqualTo(0.90),
        reason: score.misses.join('\n'),
      );
    });
  });

  group('speed (plan, 8-2: under 100 ms for 5,000 contacts and 5 guesses '
      'on a mid-range phone)', () {
    // The bound here is loose on purpose: a CI machine is not a phone, and
    // a timing test that fails now and then is worse than none. It catches
    // a change that makes the matcher many times slower. The real number
    // is measured with `dart run tool/bench_matcher.dart` and on a device.
    final reference = loadReferenceContacts();
    List<Contact> book(int size) => [
      for (var i = 0; i < size; i++)
        Contact(
          key: 'k$i',
          name:
              '${reference[i % reference.length].name} ${reference[(i * 7 + 3) % reference.length].name.split(' ').last}',
          phones: [PhoneEntry(number: '+999 1 $i')],
        ),
    ];
    const guesses = [
      'زنگ بزن به علی رضایی',
      'علی رضای',
      'عالی رضایی',
      'علی رازی',
      'الی رضایی',
    ];

    for (final size in [5000, 20000]) {
      test('$size contacts', () {
        final index = ContactIndex.build(book(size));
        matchContacts(index, guesses); // warm up
        final watch = Stopwatch()..start();
        final r = matchContacts(index, guesses);
        watch.stop();
        print('$size contacts, 5 guesses: ${watch.elapsedMilliseconds} ms');
        expect(r.matches, isNotEmpty);
        expect(watch.elapsedMilliseconds, lessThan(size == 5000 ? 1500 : 6000));
      });
    }
  });
}
