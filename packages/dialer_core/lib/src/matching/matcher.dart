/// Ranks contacts by how well their names match what was heard or typed
/// (plan, 8-2, step 4).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dialer_core/src/contacts/contact.dart';
import 'package:dialer_core/src/matching/contact_index.dart';
import 'package:dialer_core/src/text/command_phrases.dart';
import 'package:dialer_core/src/text/normalize.dart';
import 'package:dialer_core/src/text/phonetic_key.dart';
import 'package:dialer_core/src/text/similarity.dart';
import 'package:meta/meta.dart';

/// Tuned on the reference pairs in `seed/reference/pairs_m2.json` by
/// `tool/tune_matcher.dart`; the numbers it printed are in
/// `docs/decisions/0003-matcher-tuning.md`. Change them only together with
/// that record, and rerun `test/reference_pairs_test.dart`.
@immutable
class MatcherTuning {
  const MatcherTuning({
    this.threshold = 0.80,
    this.typedThreshold = 0.80,
    this.partialNameFloor = 0.85,
    this.laterGuessPenalty = 0.01,
    this.tieTolerance = 1e-6,
  });

  /// A spoken query below this score is "no match".
  final double threshold;

  /// A typed query below this score (and with no prefix match) is left out.
  final double typedThreshold;

  /// How much a query that names only part of a contact ("Ali" for "Ali
  /// Rezaei") keeps of its score: from this to 1, by the share of the
  /// contact's words that were said.
  final double partialNameFloor;

  /// What each later guess of the recogniser loses, so the first guess wins
  /// a tie.
  final double laterGuessPenalty;

  /// Scores closer than this are a tie, broken by star, calls, name, key.
  final double tieTolerance;
}

/// The most contacts shown for one query (plan, 8-2: at most 8).
const int maxResults = 8;

/// A contact and how well it matched.
@immutable
class ContactMatch {
  const ContactMatch(this.contact, this.score);
  final Contact contact;

  /// From 0 to 1.
  final double score;

  @override
  String toString() =>
      'ContactMatch(${contact.key}, ${score.toStringAsFixed(3)})';
}

/// What a search gave.
@immutable
class MatchResult {
  MatchResult({required this.heard, required List<ContactMatch> matches})
    : matches = List.unmodifiable(matches);

  /// The text that is shown back to the person: the first guess as heard.
  final String heard;
  final List<ContactMatch> matches;

  bool get isEmpty => matches.isEmpty;
}

/// One reading of one guess, with its words' similarity to every word of
/// the vocabulary looked up once.
class _Query {
  _Query(String folded, this.rank, _WordTable table)
    : script = scriptOf(folded) {
    final words = folded.split(' ').where((w) => w.isNotEmpty).toList();
    wordCount = words.length;
    joined = words.join();
    joinedKey = [for (final w in words) wordKey(w)].join();
    joinedKeyWeight = keyWeight(joinedKey);
    rows = [for (final w in words) table.rowFor(w)];
  }

  final Script script;
  final int rank;
  late final int wordCount;
  late final String joined;
  late final String joinedKey;
  late final double joinedKeyWeight;
  late final List<_WordRow> rows;
}

/// A heard word against every word of the vocabulary.
class _WordRow {
  _WordRow(this.length, this.similarity, this.isPrefix);

  /// The heard word's length in code units.
  final int length;
  final Float64List similarity;

  /// For typing: whether the heard word starts the vocabulary word.
  final Uint8List isPrefix;
}

/// The rows of one search, by heard word. Guesses share most words, so
/// each distinct word is compared with the vocabulary once.
class _WordTable {
  _WordTable(this.vocabulary);
  final WordVocabulary vocabulary;
  final Map<String, _WordRow> _rows = {};

  _WordRow rowFor(String word) => _rows.putIfAbsent(word, () {
    final key = wordKey(word);
    final weight = keyWeight(key);
    final script = scriptOf(word);
    final n = vocabulary.length;
    final similarity = Float64List(n);
    final isPrefix = Uint8List(n);
    for (var v = 0; v < n; v++) {
      final other = vocabulary.words[v];
      final otherKey = vocabulary.keys[v];
      var s = _keySimilarity(key, weight, otherKey, vocabulary.keyWeights[v]);
      if (_comparableScripts(script, vocabulary.scripts[v])) {
        final text = jaroWinkler(word, other);
        if (text > s) s = text;
      }
      similarity[v] = s;
      if (other.startsWith(word) ||
          (key.length >= 2 && otherKey.startsWith(key))) {
        isPrefix[v] = 1;
      }
    }
    return _WordRow(word.length, similarity, isPrefix);
  });
}

/// [keySimilarity] with the weights already known, and a quick zero when
/// the weights alone are too far apart.
double _keySimilarity(String a, double wa, String b, double wb) {
  if (a == b) return a.isEmpty ? 0 : 1;
  final longest = math.max(wa, wb);
  if (longest == 0 || (wa - wb).abs() >= longest * 0.5) return 0;
  return math.max(0, 1 - keyDistance(a, b) / longest);
}

bool _comparableScripts(Script a, Script b) =>
    a == b && a != Script.mixed && a != Script.none;

/// The score of one query against one name.
///
/// Work that cannot lift the score above [floor] (the best this contact
/// already has, or the threshold) is skipped; the result is then only
/// known to be at most [floor], which is all the caller needs.
double _score(
  _Query q,
  IndexedName n,
  WordVocabulary vocabulary,
  MatcherTuning tuning, {
  required bool typed,
  required double floor,
}) {
  final ids = n.wordIds;
  if (q.wordCount == 0 || ids.isEmpty) return 0;
  // Word by word: each word said is matched to its best word of the name.
  var sum = 0.0;
  var used = 0;
  var usedMask = 0;
  for (final row in q.rows) {
    var best = 0.0;
    var bestAt = -1;
    for (var j = 0; j < ids.length; j++) {
      final s = row.similarity[ids[j]];
      if (s > best) {
        best = s;
        bestAt = j;
      }
    }
    sum += best;
    if (best >= 0.8 && bestAt >= 0 && bestAt < 30) {
      final bit = 1 << bestAt;
      if (usedMask & bit == 0) {
        usedMask |= bit;
        used++;
      }
    }
  }
  final coverage = sum / q.wordCount;
  final share = used / ids.length;
  final partial = tuning.partialNameFloor;
  var score = coverage * (partial + (1 - partial) * share);
  if (typed) {
    final prefix = _prefixScore(q, n, vocabulary);
    if (prefix > score) score = prefix;
  }
  // When the word counts differ, the person or the recogniser may have
  // split or joined a name («عبد الله», «عبدالله»): compare whole names,
  // spaces ignored. Only when that could beat what is already there.
  if (q.wordCount != ids.length) {
    final bar = math.max(score, floor);
    final wq = q.joinedKeyWeight;
    final wn = n.joinedKeyWeight;
    final longest = math.max(wq, wn);
    if (longest > 0 && 1 - (wq - wn).abs() / longest > bar) {
      final whole = _keySimilarity(q.joinedKey, wq, n.joinedKey, wn);
      if (whole > score) score = whole;
    }
    if (_comparableScripts(q.script, n.script)) {
      final shorter = math.min(q.joined.length, n.joined.length);
      final longer = math.max(q.joined.length, n.joined.length);
      // Jaro-Winkler rewards a shared start; a name that is only the start
      // of the other is not the same name.
      final lengthFactor = 0.5 + 0.5 * shorter / longer;
      if (lengthFactor > math.max(score, floor)) {
        final text = jaroWinkler(q.joined, n.joined) * lengthFactor;
        if (text > score) score = text;
      }
    }
  }
  return score;
}

/// For typing: every typed word starts a word of the name.
double _prefixScore(_Query q, IndexedName n, WordVocabulary vocabulary) {
  var typedLength = 0;
  var matchedLength = 0;
  for (final row in q.rows) {
    var found = -1;
    for (final id in n.wordIds) {
      if (row.isPrefix[id] == 1) {
        found = id;
        break;
      }
    }
    if (found < 0) return 0;
    typedLength += row.length;
    matchedLength += vocabulary.words[found].length;
  }
  if (matchedLength == 0) return 0;
  return 0.9 + 0.1 * math.min(1, typedLength / matchedLength);
}

/// Ranks the contacts of [index] against [hypotheses]: the recogniser's
/// guesses, best first, or the one text that was typed ([typed]).
///
/// The score of a contact is the best over every guess, every reading of
/// the guess (with and without command words) and every name of the
/// contact. Equal scores are ordered by star, then by [callCounts] (calls
/// made from this app, by contact key), then by name, then by key, so the
/// order never depends on chance.
MatchResult matchContacts(
  ContactIndex index,
  List<String> hypotheses, {
  bool typed = false,
  Map<String, int> callCounts = const {},
  int limit = maxResults,
  MatcherTuning tuning = const MatcherTuning(),
}) {
  final heard = hypotheses.isEmpty ? '' : hypotheses.first.trim();
  final table = _WordTable(index.vocabulary);
  final queries = <_Query>[];
  final seen = <String>{};
  for (var rank = 0; rank < hypotheses.length; rank++) {
    final readings = typed
        ? [normalizeText(hypotheses[rank])]
        : queryVariants(hypotheses[rank]);
    for (final reading in readings) {
      // The same reading from a later guess adds nothing.
      if (reading.isNotEmpty && seen.add(reading)) {
        queries.add(_Query(reading, rank, table));
      }
    }
  }
  if (queries.isEmpty || index.isEmpty) {
    return MatchResult(heard: heard, matches: const []);
  }
  final threshold = typed ? tuning.typedThreshold : tuning.threshold;
  final scored = <(IndexedContact, double)>[];
  for (final entry in index.entries) {
    var best = 0.0;
    for (final q in queries) {
      final penalty = 1 - tuning.laterGuessPenalty * q.rank;
      for (final name in entry.names) {
        final floor = math.max(best, threshold) / penalty;
        final s =
            _score(
              q,
              name,
              index.vocabulary,
              tuning,
              typed: typed,
              floor: floor,
            ) *
            penalty;
        if (s > best) best = s;
      }
      if (best >= 1) break;
    }
    if (best >= threshold) scored.add((entry, best));
  }
  scored.sort((a, b) {
    final byScore = b.$2 - a.$2;
    if (byScore.abs() > tuning.tieTolerance) return byScore > 0 ? 1 : -1;
    final x = a.$1.contact;
    final y = b.$1.contact;
    if (x.starred != y.starred) return x.starred ? -1 : 1;
    final calls = (callCounts[y.key] ?? 0).compareTo(callCounts[x.key] ?? 0);
    if (calls != 0) return calls;
    final byName = a.$1.sortKey.compareTo(b.$1.sortKey);
    if (byName != 0) return byName;
    return x.key.compareTo(y.key);
  });
  return MatchResult(
    heard: heard,
    matches: [
      for (final (entry, score) in scored.take(limit))
        ContactMatch(entry.contact, score),
    ],
  );
}
