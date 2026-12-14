import 'dart:async';
import 'dart:isolate';

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/src/state/match_worker.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// On Android and desktops: a long-lived isolate holds the index, so
/// neither building it nor searching it takes time from drawing frames.
MatchWorker createMatchWorker() => IsolateMatchWorker();

/// The search the isolate runs. A top-level or static function, so it can
/// be sent to the isolate; tests pass one that fails on purpose.
typedef MatchFunction = MatchResult Function(
  ContactIndex index,
  List<String> hypotheses, {
  required bool typed,
  required Map<String, int> callCounts,
});

MatchResult _defaultMatch(
  ContactIndex index,
  List<String> hypotheses, {
  required bool typed,
  required Map<String, int> callCounts,
}) => matchContacts(index, hypotheses, typed: typed, callCounts: callCounts);

/// Runs [MatchFunction] in an isolate.
///
/// - A failure inside one request fails that request only.
/// - If the isolate dies, a new one is started with the last address book,
///   and the requests that were waiting are sent to it once. A request
///   whose second isolate dies too fails, so none waits for ever.
/// - After [dispose] every request fails and no isolate is started again.
class IsolateMatchWorker implements MatchWorker {
  IsolateMatchWorker({this._matcher = _defaultMatch});

  final MatchFunction _matcher;

  /// The isolate in use, or being started; null before the first request,
  /// after the isolate died and after [dispose].
  _Session? _live;
  Future<_Session>? _opening;

  /// The last address book, to give a restarted isolate. Kept only in
  /// memory, like the rest of the contacts.
  List<Contact>? _contacts;

  /// The isolate died holding [_contacts]: a new one must be given them.
  bool _indexLost = false;
  bool _disposed = false;
  int _nextId = 0;

  @override
  Future<int> setContacts(List<Contact> contacts) async {
    _contacts = contacts;
    return (await _ask(_SetContacts(contacts)))! as int;
  }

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
    _disposed = true;
    _contacts = null;
    final session = _live;
    _live = null;
    _opening = null;
    session?.close(kill: true);
  }

  /// Ends the isolate as a crash would. Completes once its end is seen.
  @visibleForTesting
  Future<void> debugKillIsolate() {
    final session = _live;
    final isolate = session?.isolate;
    if (session == null || isolate == null) return Future.value();
    isolate.kill(priority: Isolate.immediate);
    return session.ended.future;
  }

  /// Whether an isolate is running or being started.
  @visibleForTesting
  bool get debugIsRunning => _live != null;

  Future<Object?> _ask(Object request, {bool resent = false}) async {
    if (_disposed) throw StateError('matcher stopped');
    final session = await (_opening ??= _open());
    return await session.ask(_nextId++, request, resent: resent);
  }

  Future<_Session> _open() async {
    final session = _Session(onEnd: _ended);
    _live = session;
    try {
      session.isolate = await Isolate.spawn(
        _main,
        (session.inbox.sendPort, _matcher),
        onExit: session.inbox.sendPort,
        debugName: 'matcher',
      );
    } on Object {
      session.close(kill: false);
      rethrow;
    }
    if (_disposed || session.isClosed) {
      // Closed while it was starting: nobody else can end this isolate.
      session.isolate?.kill(priority: Isolate.immediate);
      session.close(kill: false);
      throw StateError('matcher stopped');
    }
    await session.ready.future;
    final contacts = _contacts;
    if (_indexLost && contacts != null) {
      // Not sent again if this isolate dies too: the caller's request is.
      await session.ask(_nextId++, _SetContacts(contacts), resent: true);
    }
    _indexLost = false;
    return session;
  }

  void _ended(_Session session, List<_Waiting> orphans) {
    if (identical(_live, session)) {
      _live = null;
      _opening = null;
      _indexLost = true;
    }
    for (final orphan in orphans) {
      unawaited(
        _ask(
          orphan.request,
          resent: true,
        ).then(orphan.done.complete, onError: orphan.done.completeError),
      );
    }
  }
}

/// A request sent to an isolate and not answered yet.
class _Waiting {
  _Waiting(this.request, {required this.resent});
  final Object request;
  final bool resent;
  final done = Completer<Object?>();
}

/// One isolate and the requests waiting on it.
class _Session {
  _Session({required this.onEnd}) {
    inbox.listen(_receive);
    // Its failure reaches whoever waits on it; none is an error by itself.
    ready.future.ignore();
  }

  /// Called once, when the isolate is gone; `orphans` are the requests to
  /// send to the next one.
  final void Function(_Session session, List<_Waiting> orphans) onEnd;
  final inbox = ReceivePort();
  final ready = Completer<SendPort>();
  final ended = Completer<void>();
  final Map<int, _Waiting> _pending = {};
  Isolate? isolate;
  bool isClosed = false;

  Future<Object?> ask(int id, Object request, {required bool resent}) {
    if (isClosed) return Future.error(StateError('matcher stopped'));
    final waiting = _Waiting(request, resent: resent);
    _pending[id] = waiting;
    unawaited(
      ready.future.then(
        (port) => port.send((id, request)),
        onError: (Object _) {},
      ),
    );
    return waiting.done.future;
  }

  void _receive(Object? message) {
    switch (message) {
      case final SendPort port:
        if (!ready.isCompleted) ready.complete(port);
      case (final int id, final bool ok, final Object? value):
        final done = _pending.remove(id)?.done;
        if (ok) {
          done?.complete(value);
        } else {
          done?.completeError(StateError('match failed: $value'));
        }
      case null:
        // The isolate ended (onExit sends null) without being told to.
        close(kill: false, crashed: true);
    }
  }

  void close({required bool kill, bool crashed = false}) {
    if (isClosed) return;
    isClosed = true;
    if (kill) isolate?.kill(priority: Isolate.immediate);
    inbox.close();
    final stopped = StateError('matcher stopped');
    if (!ready.isCompleted) ready.completeError(stopped);
    final orphans = <_Waiting>[];
    for (final waiting in _pending.values) {
      if (crashed && !waiting.resent) {
        orphans.add(waiting);
      } else {
        waiting.done.completeError(stopped);
      }
    }
    _pending.clear();
    onEnd(this, orphans);
    ended.complete();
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

void _main((SendPort, MatchFunction) start) {
  final (replies, matcher) = start;
  final requests = ReceivePort();
  replies.send(requests.sendPort);
  var index = ContactIndex.empty;
  requests.listen((message) {
    final (id, request) = message as (int, Object);
    try {
      switch (request) {
        case _SetContacts(:final contacts):
          index = ContactIndex.build(contacts);
          replies.send((id, true, index.length));
        case _Match(:final hypotheses, :final typed, :final callCounts):
          replies.send((
            id,
            true,
            matcher(index, hypotheses, typed: typed, callCounts: callCounts),
          ));
      }
    } on Object catch (e) {
      // Only the kind of failure: the message may hold what was searched.
      replies.send((id, false, e.runtimeType.toString()));
    }
  });
}
