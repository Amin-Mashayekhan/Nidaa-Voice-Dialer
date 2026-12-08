import 'package:dialer_core/dialer_core.dart';

export 'match_worker_inline.dart'
    if (dart.library.isolate) 'match_worker_isolate.dart'
    show createMatchWorker;

/// Builds the index and runs searches away from the screen's thread where
/// the platform has one (plan, 8-2: "on a background thread"). A browser
/// has no isolate in the same sense, so there the work runs inline.
abstract interface class MatchWorker {
  /// Replaces the address book. Searches sent after this see the new one.
  Future<int> setContacts(List<Contact> contacts);

  Future<MatchResult> match(
    List<String> hypotheses, {
    required bool typed,
    Map<String, int> callCounts = const {},
  });

  Future<void> dispose();
}

/// Runs on the calling thread. For tests, and for the browser.
class InlineMatchWorker implements MatchWorker {
  ContactIndex _index = ContactIndex.empty;

  @override
  Future<int> setContacts(List<Contact> contacts) async {
    _index = ContactIndex.build(contacts);
    return _index.length;
  }

  @override
  Future<MatchResult> match(
    List<String> hypotheses, {
    required bool typed,
    Map<String, int> callCounts = const {},
  }) async =>
      matchContacts(_index, hypotheses, typed: typed, callCounts: callCounts);

  @override
  Future<void> dispose() async {}
}
