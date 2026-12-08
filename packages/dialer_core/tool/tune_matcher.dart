// A command-line tool: its output is the point.
// ignore_for_file: avoid_print

// Prints how the matcher does on the reference pairs (seed/reference) for a
// range of thresholds, and the cases it gets wrong at the current tuning.
//
//   cd packages/dialer_core && dart run tool/tune_matcher.dart [--misses]
//
// Use it when changing the matcher or `MatcherTuning`, and write what it
// printed into docs/decisions/0003-matcher-tuning.md.

import 'package:dialer_core/dialer_core.dart';

import '../test/support/reference_data.dart';

void main(List<String> args) {
  final index = ContactIndex.build(loadReferenceContacts());
  final pairs = loadReferencePairs();
  print('contacts ${index.length}, pairs ${pairs.length}');
  final watch = Stopwatch()..start();
  // Every pair once, with a low threshold; each threshold then filters.
  final ranked = [
    for (final p in pairs)
      matchContacts(index, [
        p.heard,
      ], tuning: const MatcherTuning(threshold: 0.5)),
  ];
  print(
    'matched in ${watch.elapsedMilliseconds} ms '
    '(${(watch.elapsedMicroseconds / pairs.length / 1000).toStringAsFixed(2)} ms a pair)',
  );
  for (final t in [
    0.70,
    0.74,
    0.76,
    0.78,
    0.80,
    0.82,
    0.84,
    0.86,
    0.88,
    0.90,
  ]) {
    var top1 = 0;
    var top5 = 0;
    var named = 0;
    var none = 0;
    var noneEmpty = 0;
    for (var i = 0; i < pairs.length; i++) {
      final keys = [
        for (final m in ranked[i].matches)
          if (m.score >= t) m.contact.key,
      ];
      if (pairs[i].isNone) {
        none++;
        if (keys.isEmpty) noneEmpty++;
        continue;
      }
      named++;
      if (keys.isNotEmpty && pairs[i].expected.contains(keys.first)) top1++;
      if (keys.take(5).any(pairs[i].expected.contains)) top5++;
    }
    String pct(int a, int b) => '${(100 * a / b).toStringAsFixed(1)}%';
    print(
      'threshold ${t.toStringAsFixed(2)}: top-1 ${pct(top1, named)}, '
      'top-5 ${pct(top5, named)}, none ${pct(noneEmpty, none)}',
    );
  }
  final current = scoreReference(index, pairs);
  print('current tuning: $current');
  if (args.contains('--misses')) {
    current.misses.forEach(print);
  }
}
