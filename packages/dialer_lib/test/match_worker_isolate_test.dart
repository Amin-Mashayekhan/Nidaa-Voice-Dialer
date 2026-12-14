/// The real matcher isolate (Android, desktop). Runs on real isolates, so
/// nothing here uses fake time.
library;

import 'dart:async';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/state/match_worker_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

/// A matcher that fails for one word, to stand in for a defect in the
/// matcher that only some input reaches. Top level, so it can be sent to
/// the isolate.
MatchResult failingMatcher(
  ContactIndex index,
  List<String> hypotheses, {
  required bool typed,
  required Map<String, int> callCounts,
}) {
  if (hypotheses.first == 'boom') throw StateError('matcher defect');
  return matchContacts(index, hypotheses, typed: typed, callCounts: callCounts);
}

const Duration _patience = Duration(seconds: 20);

void main() {
  test('builds the index and searches it in the isolate', () async {
    final worker = IsolateMatchWorker();
    addTearDown(worker.dispose);
    expect(await worker.setContacts(sampleContacts()).timeout(_patience), 5);
    final result = await worker
        .match(
          const ['علی رضایی'],
          typed: false,
          callCounts: const {'k-ali': 2},
        )
        .timeout(_patience);
    expect(result.matches.first.contact.key, 'k-ali');
    // What comes back is the whole contact, numbers included.
    expect(result.matches.first.contact.phones.single.number, '0912 111 2233');
  });

  test('a newer address book replaces the old one', () async {
    final worker = IsolateMatchWorker();
    addTearDown(worker.dispose);
    await worker.setContacts(sampleContacts()).timeout(_patience);
    expect(await worker.setContacts(const []).timeout(_patience), 0);
    final result = await worker
        .match(const ['john'], typed: true)
        .timeout(_patience);
    expect(result.isEmpty, isTrue);
  });

  test(
    'a failure inside the isolate fails that request only, not the rest',
    () async {
      final worker = IsolateMatchWorker(matcher: failingMatcher);
      addTearDown(worker.dispose);
      await worker.setContacts(sampleContacts()).timeout(_patience);
      await expectLater(
        worker.match(const ['boom'], typed: true).timeout(_patience),
        throwsA(isNot(isA<TimeoutException>())),
      );
      // The isolate and its index are still there.
      final result = await worker
          .match(const ['john'], typed: true)
          .timeout(_patience);
      expect(result.matches.first.contact.key, 'k-john');
    },
  );

  test('an isolate that died is started again with the contacts', () async {
    final worker = IsolateMatchWorker();
    addTearDown(worker.dispose);
    await worker.setContacts(sampleContacts()).timeout(_patience);
    final gone = worker.debugKillIsolate();
    await gone.timeout(_patience);
    final result = await worker
        .match(const ['john'], typed: true)
        .timeout(_patience);
    expect(result.matches.first.contact.key, 'k-john');
  });

  test('requests waiting when the isolate dies are answered', () async {
    final worker = IsolateMatchWorker();
    addTearDown(worker.dispose);
    await worker.setContacts(sampleContacts()).timeout(_patience);
    final gone = worker.debugKillIsolate();
    // Sent before the isolate's end is known here: it is either answered
    // by the new isolate or fails; it never waits for ever.
    final waiting = worker.match(const ['john'], typed: true);
    await gone.timeout(_patience);
    try {
      final result = await waiting.timeout(_patience);
      expect(result.matches.first.contact.key, 'k-john');
      // ignore: avoid_catching_errors, the worker reports a stop as StateError.
    } on StateError {
      // Fine: the caller shows "no match" and the next search works.
    }
    final next = await worker
        .match(const ['john'], typed: true)
        .timeout(_patience);
    expect(next.matches.first.contact.key, 'k-john');
  });

  test('dispose while the isolate starts leaves nothing waiting', () async {
    final worker = IsolateMatchWorker();
    final first = worker.setContacts(sampleContacts());
    await worker.dispose();
    await expectLater(first.timeout(_patience), throwsA(isA<StateError>()));
  });

  test('after dispose a request fails and starts no new isolate', () async {
    final worker = IsolateMatchWorker();
    await worker.setContacts(sampleContacts()).timeout(_patience);
    await worker.dispose();
    await expectLater(
      worker.match(const ['john'], typed: true).timeout(_patience),
      throwsA(isA<StateError>()),
    );
    expect(worker.debugIsRunning, isFalse);
  });
}
