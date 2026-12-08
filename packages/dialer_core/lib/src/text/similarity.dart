/// String similarity measures, written here so that the core has no
/// dependency (the plan's Apache Commons Text is a JVM library).
///
/// They run on UTF-16 code units, read in place: Persian, Arabic and Latin
/// letters are all single code units, and nothing is allocated per letter.
/// The matcher calls these hundreds of thousands of times per search.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Jaro-Winkler similarity of [a] and [b], from 0 (nothing alike) to 1
/// (equal). Made for short strings such as names.
double jaroWinkler(String a, String b) {
  if (a == b) return a.isEmpty ? 0 : 1;
  final n = a.length;
  final m = b.length;
  if (n == 0 || m == 0) return 0;
  final window = math.max(0, math.max(n, m) ~/ 2 - 1);
  final aMatched = Uint8List(n);
  final bMatched = Uint8List(m);
  var matches = 0;
  for (var i = 0; i < n; i++) {
    final from = math.max(0, i - window);
    final to = math.min(m - 1, i + window);
    final c = a.codeUnitAt(i);
    for (var j = from; j <= to; j++) {
      if (bMatched[j] == 1 || b.codeUnitAt(j) != c) continue;
      aMatched[i] = 1;
      bMatched[j] = 1;
      matches++;
      break;
    }
  }
  if (matches == 0) return 0;
  var transpositions = 0;
  var k = 0;
  for (var i = 0; i < n; i++) {
    if (aMatched[i] == 0) continue;
    while (bMatched[k] == 0) {
      k++;
    }
    if (a.codeUnitAt(i) != b.codeUnitAt(k)) transpositions++;
    k++;
  }
  final mm = matches.toDouble();
  final jaro = (mm / n + mm / m + (mm - transpositions / 2) / mm) / 3;
  var prefix = 0;
  final limit = math.min(4, math.min(n, m));
  while (prefix < limit && a.codeUnitAt(prefix) == b.codeUnitAt(prefix)) {
    prefix++;
  }
  return jaro + prefix * 0.1 * (1 - jaro);
}

/// What an edit of a vowel of the key costs. Vowels are cheap because
/// Persian leaves short vowels unwritten and recognisers often drop or
/// change them.
const double vowelCost = 0.5;

/// What adding or dropping an "a" costs. Lower than the other vowels:
/// Persian always writes a long "a" (ا) and Finglish writes it as a plain
/// "a", which the key must treat as short.
const double aCost = 0.3;

/// What swapping two consonants that recognisers often confuse costs.
const double nearConsonantCost = 0.6;

/// A long vowel against the consonant written with the same letter (و is
/// u or v, ی is i or y): the script does not say which.
const double glideCost = 0.5;

/// Consonants a recogniser often confuses, one group per string.
const List<String> nearConsonantGroups = [
  'bp', 'td', 'kgq', 'sSz', 'jZc', 'mn', 'fv', 'hx', //
];

const int _space = 0x20;

bool _isVowel(int c) => c == 0x61 || c == 0x69 || c == 0x75; // a i u

/// Substitution costs between key letters, by code unit (all ASCII).
final Float64List _substitutionTable = _buildSubstitutions();

Float64List _buildSubstitutions() {
  final table = Float64List(128 * 128);
  for (var x = 0; x < 128; x++) {
    for (var y = 0; y < 128; y++) {
      double cost;
      if (x == y) {
        cost = 0;
      } else if (_isVowel(x) && _isVowel(y)) {
        cost = vowelCost;
      } else {
        cost = 1;
      }
      table[x * 128 + y] = cost;
    }
  }
  for (final group in nearConsonantGroups) {
    for (final x in group.codeUnits) {
      for (final y in group.codeUnits) {
        if (x != y) table[x * 128 + y] = nearConsonantCost;
      }
    }
  }
  for (final (x, y) in [(0x75, 0x76), (0x69, 0x79)]) {
    // u-v, i-y
    table[x * 128 + y] = glideCost;
    table[y * 128 + x] = glideCost;
  }
  return table;
}

double _weight(int c) {
  if (c == _space) return 0;
  if (c == 0x61) return aCost;
  return _isVowel(c) ? vowelCost : 1;
}

double _substitution(int x, int y) {
  if (x == y) return 0;
  if (x >= 128 || y >= 128) return 1;
  return _substitutionTable[x * 128 + y];
}

/// Weighted Damerau-Levenshtein distance (optimal string alignment) of two
/// sound-alike keys.
double keyDistance(String a, String b) {
  final n = a.length;
  final m = b.length;
  var twoBack = Float64List(m + 1);
  var previous = Float64List(m + 1);
  var current = Float64List(m + 1);
  for (var j = 1; j <= m; j++) {
    previous[j] = previous[j - 1] + _weight(b.codeUnitAt(j - 1));
  }
  for (var i = 1; i <= n; i++) {
    final ai = a.codeUnitAt(i - 1);
    final wa = _weight(ai);
    current[0] = previous[0] + wa;
    for (var j = 1; j <= m; j++) {
      final bj = b.codeUnitAt(j - 1);
      var best = previous[j] + wa;
      final insert = current[j - 1] + _weight(bj);
      if (insert < best) best = insert;
      final swap = previous[j - 1] + _substitution(ai, bj);
      if (swap < best) best = swap;
      if (i > 1 &&
          j > 1 &&
          ai == b.codeUnitAt(j - 2) &&
          a.codeUnitAt(i - 2) == bj &&
          ai != bj) {
        final transpose = twoBack[j - 2] + 1;
        if (transpose < best) best = transpose;
      }
      current[j] = best;
    }
    final spare = twoBack;
    twoBack = previous;
    previous = current;
    current = spare;
  }
  return previous[m];
}

/// The total weight of a key: what deleting all of it costs.
double keyWeight(String key) {
  var total = 0.0;
  for (var i = 0; i < key.length; i++) {
    total += _weight(key.codeUnitAt(i));
  }
  return total;
}

/// Similarity of two sound-alike keys, from 0 to 1.
double keySimilarity(String a, String b) {
  if (a == b) return a.isEmpty ? 0 : 1;
  final longest = math.max(keyWeight(a), keyWeight(b));
  if (longest == 0) return 0;
  // The distance is at least the difference of the weights: skip the
  // table when that alone puts the pair at zero.
  final gap = (keyWeight(a) - keyWeight(b)).abs();
  if (gap >= longest) return 0;
  return math.max(0, 1 - keyDistance(a, b) / longest);
}
