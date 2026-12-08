/// What the app merely remembers: how often each contact was called from
/// the app, by contact key (plan, 6, T4, the `memory` file). Losing it
/// costs nothing but the order of equal results, so a damaged file is
/// thrown away.
library;

import 'dart:convert';

import 'package:dialer_core/src/settings/app_settings.dart';
import 'package:meta/meta.dart';

/// The most contacts remembered. Past this, the least-called are forgotten
/// so the file cannot grow without end.
const int maxRememberedContacts = 2000;

@immutable
class CallMemory {
  CallMemory([Map<String, int> counts = const {}])
    : counts = Map.unmodifiable(counts);

  /// Calls made from the app, by contact key. Never a name or a number.
  final Map<String, int> counts;

  /// This memory with one more call to [contactKey], kept within
  /// [maxRememberedContacts].
  CallMemory withCall(String contactKey) {
    final next = Map<String, int>.of(counts);
    next[contactKey] = (next[contactKey] ?? 0) + 1;
    if (next.length > maxRememberedContacts) {
      final byCount = next.entries.toList()
        ..sort((a, b) {
          final c = a.value.compareTo(b.value);
          return c != 0 ? c : a.key.compareTo(b.key);
        });
      var excess = next.length - maxRememberedContacts;
      for (final e in byCount) {
        if (excess == 0) break;
        if (e.key == contactKey) continue;
        next.remove(e.key);
        excess--;
      }
    }
    return CallMemory(next);
  }

  @override
  bool operator ==(Object other) =>
      other is CallMemory &&
      other.counts.length == counts.length &&
      counts.entries.every((e) => other.counts[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(
    counts.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

abstract final class CallMemoryCodec {
  static const int formatVersion = 1;

  static String encode(CallMemory m) =>
      jsonEncode({'formatVersion': formatVersion, 'counts': m.counts});

  /// Throws [UnreadableDocument] when [text] cannot be used.
  static CallMemory decode(String text) {
    final json = decodeDocument(text, currentVersion: formatVersion);
    final raw = json['counts'];
    final counts = <String, int>{};
    if (raw is Map<String, Object?>) {
      for (final e in raw.entries) {
        final v = e.value;
        if (e.key.isNotEmpty && v is int && v > 0) counts[e.key] = v;
      }
    }
    return CallMemory(counts);
  }
}
