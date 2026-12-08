// A command-line tool: its output is the point.
// ignore_for_file: avoid_print

// Times one search of five guesses in books of 5,000 and 20,000 contacts.
// Compile it ahead of time for a number close to a release build:
//
//   cd packages/dialer_core
//   dart compile exe tool/bench_matcher.dart -o build/bench.exe
//   build/bench.exe
//
// The plan's target (8-2) is under 100 ms for 5,000 contacts on a
// mid-range phone; a desktop number is only a first sign.

import 'package:dialer_core/dialer_core.dart';

import '../test/support/reference_data.dart';

void main() {
  final reference = loadReferenceContacts();
  const guesses = [
    'زنگ بزن به علی رضایی',
    'علی رضای',
    'عالی رضایی',
    'علی رازی',
    'الی رضایی',
  ];
  for (final size in [5000, 20000]) {
    final book = [
      for (var i = 0; i < size; i++)
        Contact(
          key: 'k$i',
          name:
              '${reference[i % reference.length].name} '
              '${reference[(i * 7 + 3) % reference.length].name.split(' ').last}',
          phones: [PhoneEntry(number: '+999 1 $i')],
        ),
    ];
    final build = Stopwatch()..start();
    final index = ContactIndex.build(book);
    build.stop();
    final times = <int>[];
    for (var run = 0; run < 7; run++) {
      final watch = Stopwatch()..start();
      matchContacts(index, guesses);
      times.add(watch.elapsedMicroseconds);
    }
    times.sort();
    print(
      '$size contacts: index ${build.elapsedMilliseconds} ms, '
      'search median ${(times[3] / 1000).toStringAsFixed(1)} ms, '
      'worst ${(times.last / 1000).toStringAsFixed(1)} ms',
    );
  }
}
