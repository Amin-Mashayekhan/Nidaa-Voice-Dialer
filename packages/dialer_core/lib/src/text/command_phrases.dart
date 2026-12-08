/// Command words a person may say around the name ("call ...", «زنگ بزن
/// به ...», «اتصل ب...»). They are removed before matching (plan, 8-2,
/// step 2). The lists are data; `command_phrases_test.dart` holds them.
library;

import 'package:dialer_core/src/text/normalize.dart';

/// Words said before the name, longest first after folding.
const List<String> _leadingPhrases = [
  // Persian
  'لطفا زنگ بزن به', 'زنگ بزن به', 'زنگ بزنم به', 'زنگ بزن',
  'تماس بگیر با', 'تماس با', 'تماس بگیر', 'شماره ی', 'شماره', 'بگیر',
  'با', 'به',
  // Arabic
  'من فضلک اتصل ب', 'اتصل علی', 'اتصل ب', 'اتصل', 'اتصال ب', 'اتصال',
  'کلم', 'دق علی', 'دق ل', 'اطلب', 'رن علی',
  // English
  'please call', 'call', 'dial', 'phone', 'ring', 'please',
];

/// Words said after the name.
const List<String> _trailingPhrases = [
  // Persian
  'رو بگیر', 'را بگیر', 'رو', 'را', 'زنگ بزن', 'تماس بگیر', 'لطفا',
  // Arabic
  'من فضلک', 'لو سمحت',
  // English
  'please', 'now', 'for me', 'on mobile', 'mobile', 'cell',
];

List<List<String>> _wordsOf(List<String> phrases) {
  final folded = [for (final p in phrases) normalizeText(p).split(' ')]
    ..sort((a, b) => b.length.compareTo(a.length));
  return folded;
}

final List<List<String>> _leading = _wordsOf(_leadingPhrases);
final List<List<String>> _trailing = _wordsOf(_trailingPhrases);

bool _startsWith(List<String> words, List<String> phrase) {
  if (phrase.length > words.length) return false;
  for (var i = 0; i < phrase.length; i++) {
    if (words[i] != phrase[i]) return false;
  }
  return true;
}

bool _endsWith(List<String> words, List<String> phrase) {
  if (phrase.length > words.length) return false;
  final offset = words.length - phrase.length;
  for (var i = 0; i < phrase.length; i++) {
    if (words[offset + i] != phrase[i]) return false;
  }
  return true;
}

/// Removes command words from the folded text [normalized].
///
/// Returns the text without them, or [normalized] unchanged when nothing
/// would be left: a contact may really be called «تماس».
String stripCommandWords(String normalized) {
  if (normalized.isEmpty) return normalized;
  var words = normalized.split(' ');
  var changed = true;
  while (changed && words.isNotEmpty) {
    changed = false;
    for (final phrase in _leading) {
      if (phrase.length < words.length && _startsWith(words, phrase)) {
        words = words.sublist(phrase.length);
        changed = true;
        break;
      }
    }
    for (final phrase in _trailing) {
      if (phrase.length < words.length && _endsWith(words, phrase)) {
        words = words.sublist(0, words.length - phrase.length);
        changed = true;
        break;
      }
    }
  }
  return words.isEmpty ? normalized : words.join(' ');
}

/// Titles that a person may or may not say, and may or may not have saved
/// («دکتر», «آقای», "Dr."). A name and a query are also compared without
/// them.
const List<String> _honorifics = [
  // Persian
  'آقای', 'آقا', 'خانم', 'دکتر', 'مهندس', 'حاج', 'حاجی', 'حاجیه', 'استاد',
  // Arabic
  'الدکتور', 'دکتور', 'المهندس', 'الحاج', 'الحاجه', 'الشیخ', 'شیخ',
  'الاستاذ', 'استاذ', 'السید', 'السیده',
  // English
  'mr', 'mrs', 'ms', 'miss', 'dr', 'eng', 'prof', 'sir',
];

final Set<String> _honorificWords = {
  for (final h in _honorifics) normalizeText(h),
};

/// [normalized] without title words, or null when it has none or is
/// nothing but titles.
String? withoutHonorifics(String normalized) {
  final words = normalized.split(' ');
  final kept = words.where((w) => !_honorificWords.contains(w)).toList();
  if (kept.length == words.length || kept.isEmpty) return null;
  return kept.join(' ');
}

/// The ways to read what was heard, best guess first.
///
/// Arabic attaches "ب" (to) to the next word: «اتصل بأحمد». The word may
/// also really start with "ب" («بسام»), so both readings are offered and the
/// matcher keeps the better one.
List<String> queryVariants(String heard) {
  final folded = normalizeText(heard);
  final stripped = stripCommandWords(folded);
  final variants = <String>[stripped];
  final words = folded.split(' ');
  final verbAt = words.indexWhere((w) => w == 'اتصل' || w == 'اتصال');
  if (verbAt >= 0 && verbAt + 1 < words.length) {
    final next = words[verbAt + 1];
    String? detached;
    if (next.startsWith('بال') && next.length > 4) {
      detached = next.substring(3);
    } else if (next.startsWith('ب') && next.length > 2) {
      detached = next.substring(1);
    }
    if (detached != null) {
      final rest = [detached, ...words.sublist(verbAt + 2)].join(' ');
      final cleaned = stripCommandWords(rest);
      if (!variants.contains(cleaned)) variants.add(cleaned);
    }
  }
  for (final v in List.of(variants)) {
    final plain = withoutHonorifics(v);
    if (plain != null && !variants.contains(plain)) variants.add(plain);
  }
  if (!variants.contains(folded)) variants.add(folded);
  return variants.where((v) => v.isNotEmpty).toList();
}
