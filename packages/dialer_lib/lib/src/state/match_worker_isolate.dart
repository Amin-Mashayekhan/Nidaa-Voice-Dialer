import 'dart:async';
import 'dart:isolate';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/state/match_worker.dart';

/// On Android and desktops: a long-lived isolate holds the index, so
/// neither building it nor searching it takes time from drawing frames.
MatchWorker createMatchWorker() => IsolateMatchWorker();

class IsolateMatchWorker implements MatchWorker {
  Future<SendPort>? _port;
  ReceivePort? _replies;
  Isolate? _isolate;
  final Map<int, Completer<Object?>> _pending = {};
  int _nextId = 0;

  Future<SendPort> _start() => _port ??= () async {
    final replies = ReceivePort();
    _replies = replies;
    final ready = Completer<SendPort>();
    replies.listen((message) {
      if (message is SendPort) {
        ready.complete(message);
        return;
      }
      final (id, value) = message as (int, Object?);
      _pending.remove(id)?.complete(value);
    });
    _isolate = await Isolate.spawn(
      _main,
      replies.sendPort,
      debugName: 'matcher',
    );
    return await ready.future;
  }();

  Future<Object?> _ask(Object request) async {
    final port = await _start();
    final id = _nextId++;
    final done = Completer<Object?>();
    _pending[id] = done;
    port.send((id, request));
    return await done.future;
  }

  @override
  Future<int> setContacts(List<Contact> contacts) async =>
      (await _ask(_SetContacts(contacts)))! as int;

  @override
  Future<MatchResult> match(
    List<String> hypotheses, {
    required bool typed,
    Map<String, int> callCounts = const {},
  }) async =>
      (await _ask(_Match(hypotheses, typed: typed, callCounts: callCounts)))!
          as MatchResult;

  @override
  Future<void> dispose() async {
    _isolate?.kill(priority: Isolate.immediate);
    _replies?.close();
    for (final c in _pending.values) {
      c.completeError(StateError('matcher stopped'));
    }
    _pending.clear();
    _port = null;
  }
}

class _SetContacts {
  const _SetContacts(this.contacts);
  final List<Contact> contacts;
}

class _Match {
  const _Match(
    this.hypotheses, {
    required this.typed,
    required this.callCounts,
  });
  final List<String> hypotheses;
  final bool typed;
  final Map<String, int> callCounts;
}

void _main(SendPort replies) {
  final requests = ReceivePort();
  replies.send(requests.sendPort);
  var index = ContactIndex.empty;
  requests.listen((message) {
    final (id, request) = message as (int, Object);
    switch (request) {
      case _SetContacts(:final contacts):
        index = ContactIndex.build(contacts);
        replies.send((id, index.length));
      case _Match(:final hypotheses, :final typed, :final callCounts):
        replies.send((
          id,
          matchContacts(
            index,
            hypotheses,
            typed: typed,
            callCounts: callCounts,
          ),
        ));
    }
  });
}
