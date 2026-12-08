import 'dart:convert';
import 'dart:io';

import 'package:dialer_core/dialer_core.dart';

/// The synthetic address book M1 and the heard-text pairs M2 (plan, 12),
/// read from `seed/reference/`. Run from the package folder.
const String referenceFolder = '../../seed/reference';

PhoneLabel _label(String raw) => PhoneLabel.values.firstWhere(
  (l) => l.name == raw,
  orElse: () => PhoneLabel.other,
);

List<Contact> loadReferenceContacts([String folder = referenceFolder]) {
  final json = jsonDecode(
    File('$folder/contacts_m1.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return [
    for (final raw in json['contacts']! as List<Object?>)
      _contact(raw! as Map<String, Object?>),
  ];
}

Contact _contact(Map<String, Object?> c) => Contact(
  key: c['id']! as String,
  name: c['name']! as String,
  altNames: [for (final a in c['alt']! as List<Object?>) a! as String],
  starred: c['starred']! as bool,
  phones: [
    for (final p
        in (c['phones']! as List<Object?>).cast<Map<String, Object?>>())
      PhoneEntry(
        number: p['number']! as String,
        label: _label(p['label']! as String),
        primary: p['primary']! as bool,
      ),
  ],
);

class ReferencePair {
  const ReferencePair(this.heard, this.expected, this.kind, this.lang);
  final String heard;
  final List<String> expected;
  final String kind;
  final String lang;
  bool get isNone => expected.isEmpty;
}

List<ReferencePair> loadReferencePairs([String folder = referenceFolder]) {
  final json = jsonDecode(
    File('$folder/pairs_m2.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return [
    for (final raw
        in (json['pairs']! as List<Object?>).cast<Map<String, Object?>>())
      ReferencePair(
        raw['heard']! as String,
        [for (final e in raw['expected']! as List<Object?>) e! as String],
        raw['kind']! as String,
        raw['lang']! as String,
      ),
  ];
}

/// How the matcher did on the pairs.
class ReferenceScore {
  int top1 = 0;
  int top5 = 0;
  int named = 0;
  int noneEmpty = 0;
  int none = 0;
  final List<String> misses = [];

  double get top1Rate => named == 0 ? 1 : top1 / named;
  double get top5Rate => named == 0 ? 1 : top5 / named;
  double get noneRate => none == 0 ? 1 : noneEmpty / none;

  @override
  String toString() =>
      'top-1 ${(top1Rate * 100).toStringAsFixed(1)}% ($top1/$named), '
      'top-5 ${(top5Rate * 100).toStringAsFixed(1)}% ($top5/$named), '
      'none ${(noneRate * 100).toStringAsFixed(1)}% ($noneEmpty/$none)';
}

ReferenceScore scoreReference(
  ContactIndex index,
  List<ReferencePair> pairs, {
  MatcherTuning tuning = const MatcherTuning(),
}) {
  final score = ReferenceScore();
  for (final pair in pairs) {
    final result = matchContacts(index, [pair.heard], tuning: tuning);
    final keys = [for (final m in result.matches) m.contact.key];
    if (pair.isNone) {
      score.none++;
      if (keys.isEmpty) {
        score.noneEmpty++;
      } else {
        score.misses.add(
          'NONE ${pair.kind} "${pair.heard}" -> ${keys.take(3)}',
        );
      }
      continue;
    }
    score.named++;
    if (keys.isNotEmpty && pair.expected.contains(keys.first)) score.top1++;
    if (keys.take(5).any(pair.expected.contains)) {
      score.top5++;
    } else {
      score.misses.add(
        'MISS ${pair.kind} "${pair.heard}" want ${pair.expected} got '
        '${result.matches.take(3).map((m) => '${m.contact.key}:${m.contact.name}:${m.score.toStringAsFixed(2)}').toList()}',
      );
    }
  }
  return score;
}
