/// A sound-alike key that puts a name written in Persian or Arabic script
/// and the same name written in Latin letters ("Finglish") into one
/// alphabet, so that «حسین» and "Hossein" compare equal.
///
/// The key alphabet:
/// - consonants: b p t s j c(ch) h x(kh) d z r Z(zh) S(sh) q f k g l m n v y
/// - long vowels: a i u
///
/// Persian does not write short vowels, so the key keeps only long ones:
/// in Latin text single "a", "e" and "o" are taken as short and dropped,
/// while "aa", "i", "u", "ou", "oo", "ee" and "ei" are long. Letters that
/// sound the same in standard Persian share one consonant (plan, 8-2,
/// step 3): ز ذ ض ظ -> z, س ث ص -> s, ت ط -> t, ق غ -> q, ح ه -> h.
/// ع and ء only carry a vowel and are dropped, as is a word-initial alef.
/// A word-final ه after a consonant is a vowel sign and is dropped; so is a
/// word-final "h" after a vowel in Latin ("Fatemeh", "Allah").
library;

import 'package:dialer_core/src/text/normalize.dart';

/// Long vowels in the key.
const String keyVowels = 'aiu';

bool isKeyVowel(String c) => keyVowels.contains(c);

const Map<int, String> _arabicScript = {
  0x0628: 'b', // ب
  0x067E: 'p', // پ
  0x062A: 't', // ت
  0x0637: 't', // ط
  0x062B: 's', // ث
  0x0633: 's', // س
  0x0635: 's', // ص
  0x062C: 'j', // ج
  0x0686: 'c', // چ
  0x062D: 'h', // ح
  0x0647: 'h', // ه
  0x062E: 'x', // خ
  0x062F: 'd', // د
  0x0630: 'z', // ذ
  0x0632: 'z', // ز
  0x0636: 'z', // ض
  0x0638: 'z', // ظ
  0x0631: 'r', // ر
  0x0698: 'Z', // ژ
  0x0634: 'S', // ش
  0x063A: 'q', // غ
  0x0642: 'q', // ق
  0x0641: 'f', // ف
  0x06A9: 'k', // ک
  0x06AF: 'g', // گ
  0x0644: 'l', // ل
  0x0645: 'm', // م
  0x0646: 'n', // ن
};

const int _alef = 0x0627;
const int _alefMadda = 0x0622;
const int _waw = 0x0648;
const int _yeh = 0x06CC;
const int _heh = 0x0647;
const int _ain = 0x0639;
const int _hamza = 0x0621;

/// The key of one folded word in Persian or Arabic script.
///
/// و and ی are vowels or consonants by position: a consonant at the start
/// of a word, after a vowel, or before ا or ی («خسروی»: v, «کیوان»: v);
/// otherwise a long vowel («کوروش»: u, «علی»: i). A word that starts with
/// ا or ع then ی or و starts with that long vowel («ایمان», «عیسی»).
String _arabicWordKey(List<int> word) {
  final out = StringBuffer();
  var previousVowel = false; // the last thing written, or a carrier alef
  for (var i = 0; i < word.length; i++) {
    final c = word[i];
    final first = i == 0;
    final last = i == word.length - 1;
    final next = last ? null : word[i + 1];
    // Before ا, or before a ی that is not itself before ا («خسروی» v,
    // but «رویا» u: there the ی is the consonant).
    final afterNext = i + 2 < word.length ? word[i + 2] : null;
    final beforeVowelLetter =
        next == _alef ||
        next == _alefMadda ||
        (next == _yeh && afterNext != _alef && afterNext != _alefMadda);
    // ع and ء carry a vowel and leave no letter in the key; they do not
    // change how the next و or ی reads («زارعی»: i, «شعیب»: i).
    if (c == _ain || c == _hamza) continue;
    if (c == _alefMadda) {
      out.write('a');
      previousVowel = true;
    } else if (c == _alef) {
      if (!first) out.write('a');
      previousVowel = true;
    } else if (c == _waw || c == _yeh) {
      final afterCarrier = i == 1 && (word[0] == _alef || word[0] == _ain);
      final consonant =
          !afterCarrier &&
          (first || previousVowel || (beforeVowelLetter && !last));
      if (c == _waw) {
        out.write(consonant ? 'v' : 'u');
      } else {
        out.write(consonant ? 'y' : 'i');
      }
      previousVowel = !consonant;
    } else if (c == _heh && last && !first && word.length > 2) {
      // A silent final heh, as in «فاطمه». Not in two-letter words.
      continue;
    } else {
      final mapped = _arabicScript[c];
      if (mapped != null) out.write(mapped);
      previousVowel = false;
    }
  }
  return out.toString();
}

/// Latin letter groups read before single letters, longest first.
const List<(String, String)> _latinGroups = [
  ('sch', 'S'),
  ('sh', 'S'),
  ('ch', 'c'),
  ('kh', 'x'),
  ('gh', 'q'),
  ('zh', 'Z'),
  ('ph', 'f'),
  ('ck', 'k'),
  ('ou', 'u'),
  ('oo', 'u'),
  ('aa', 'a'),
  ('ee', 'i'),
  ('ei', 'i'),
  ('ey', 'i'),
  ('ie', 'i'),
];

const Map<String, String> _latinSingles = {
  'b': 'b', 'c': 'k', 'd': 'd', 'f': 'f', 'g': 'g', 'h': 'h', 'j': 'j', //
  'k': 'k', 'l': 'l', 'm': 'm', 'n': 'n', 'p': 'p', 'q': 'q', 'r': 'r', //
  's': 's', 't': 't', 'v': 'v', 'w': 'v', 'z': 'z', 'i': 'i', 'u': 'u',
  'x': 'ks',
};

bool _isLatinVowelLetter(String c) => 'aeiouy'.contains(c);

/// Word endings written for «ایی» («رضایی»: Rezaei, Rezaie, Rezaee).
const List<String> _ayiEndings = ['aei', 'aie', 'aee', 'ayi', 'aii'];

/// The key of one folded word in Latin letters.
String _latinWordKey(String input) {
  var word = input;
  final out = StringBuffer();
  var i = 0;
  var end = word.length;
  var ayi = false;
  for (final ending in _ayiEndings) {
    if (word.length > ending.length + 1 && word.endsWith(ending)) {
      end = word.length - ending.length;
      ayi = true;
      break;
    }
  }
  if (ayi) word = word.substring(0, end);
  while (i < word.length) {
    var matched = false;
    for (final (group, key) in _latinGroups) {
      if (word.startsWith(group, i)) {
        out.write(key);
        i += group.length;
        matched = true;
        break;
      }
    }
    if (matched) continue;
    final c = word[i];
    final last = i == word.length - 1;
    if (c == 'h' && last && i > 0 && _isLatinVowelLetter(word[i - 1])) {
      i++; // "Fatemeh", "Allah": a silent final h.
      continue;
    }
    if (c == 'y') {
      final first = i == 0;
      final beforeVowel = !last && _isLatinVowelLetter(word[i + 1]);
      final afterVowel = !first && _isLatinVowelLetter(word[i - 1]);
      out.write(first || beforeVowel || afterVowel ? 'y' : 'i');
    } else {
      final mapped = _latinSingles[c];
      if (mapped != null) out.write(mapped);
      // a, e, o: short vowels, not written in Persian.
    }
    i++;
  }
  if (ayi) out.write('ayi');
  return out.toString();
}

/// Removes repeats of the same consonant ("mm" in "Mohammad").
String _collapseRepeats(String key) {
  final out = StringBuffer();
  String? previous;
  for (var i = 0; i < key.length; i++) {
    final c = key[i];
    if (c != previous || isKeyVowel(c)) out.write(c);
    previous = c;
  }
  return out.toString();
}

/// The sound-alike key of one folded word.
String wordKey(String normalizedWord) {
  if (normalizedWord.isEmpty) return '';
  final runes = normalizedWord.runes.toList();
  final arabic = runes.any(isArabicScriptLetter);
  final raw = arabic
      ? _arabicWordKey(runes.where(isArabicScriptLetter).toList())
      : _latinWordKey(normalizedWord);
  return _collapseRepeats(raw);
}

/// The key of folded text: one key per word, joined by spaces.
String phoneticKey(String normalized) =>
    normalized.split(' ').map(wordKey).where((k) => k.isNotEmpty).join(' ');
