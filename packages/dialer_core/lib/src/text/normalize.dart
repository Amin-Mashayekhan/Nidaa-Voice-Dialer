/// Folds text so that a saved name and what a recogniser heard compare
/// equal when a person would call them the same.
///
/// Unicode normalisation (NFC/NFKC) does not unify the Arabic and Persian
/// forms of the same letter, so the table is applied by hand (plan, 8-2,
/// step 1). The order matters: the letter table runs on single code points,
/// so a decomposed "ئ" never reaches it. "آ" is left alone: it is a long
/// vowel and the sound-alike key needs it.
library;

/// Letters that are folded to one form.
const Map<int, int> _letterFolds = {
  0x064A: 0x06CC, // ي Arabic yeh -> ی
  0x0649: 0x06CC, // ى alef maksura -> ی
  0x0626: 0x06CC, // ئ yeh with hamza -> ی
  0x0643: 0x06A9, // ك Arabic kaf -> ک
  0x0629: 0x0647, // ة teh marbuta -> ه
  0x06C0: 0x0647, // ۀ heh with yeh -> ه
  0x06C1: 0x0647, // ہ heh goal -> ه
  0x06D5: 0x0647, // ە ae -> ه
  0x0623: 0x0627, // أ -> ا
  0x0625: 0x0627, // إ -> ا
  0x0671: 0x0627, // ٱ alef wasla -> ا
  0x0624: 0x0648, // ؤ -> و
};

/// Latin letters with marks, folded to the plain letter.
const Map<String, String> _latinFolds = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ı': 'i', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ō': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', //
  'ç': 'c', 'ñ': 'n', 'ş': 's', 'ğ': 'g', 'ß': 'ss',
};

bool _isRemovedMark(int c) =>
    c == 0x0640 || // tatweel
    (c >= 0x064B && c <= 0x0652) || // harakat
    c == 0x0654 || // combining hamza above
    c == 0x0655 || // combining hamza below
    c == 0x0670 || // superscript alef
    c == 0x200D || // zero-width joiner
    c == 0x200E || // left-to-right mark
    c == 0x200F || // right-to-left mark
    (c >= 0x202A && c <= 0x202E) || // bidi embeddings
    (c >= 0x2066 && c <= 0x2069) || // bidi isolates
    c == 0xFEFF; // byte-order mark

/// Persian and Arabic letters kept after folding: the Arabic letter block
/// without punctuation, digits and marks.
bool isArabicScriptLetter(int c) =>
    (c >= 0x0621 && c <= 0x063A) ||
    (c >= 0x0641 && c <= 0x064A) ||
    (c >= 0x0671 && c <= 0x06D3) ||
    c == 0x06D5;

bool _isLatinLetter(int c) => c >= 0x61 && c <= 0x7A; // a-z after lowering

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;

int _foldDigit(int c) {
  if (c >= 0x0660 && c <= 0x0669) return 0x30 + c - 0x0660;
  if (c >= 0x06F0 && c <= 0x06F9) return 0x30 + c - 0x06F0;
  return c;
}

/// Folds [input]: one form per letter, no marks, Latin digits, lower-case
/// Latin, punctuation and every kind of space become one plain space, and
/// no space at either end.
String normalizeText(String input) {
  final lowered = input.toLowerCase();
  final out = StringBuffer();
  var pendingSpace = false;
  for (final rune in lowered.runes) {
    if (_isRemovedMark(rune)) continue;
    var c = _foldDigit(_letterFolds[rune] ?? rune);
    // Marked Latin letters sit between U+00C0 and U+024F.
    final latin = c >= 0xC0 && c < 0x250
        ? _latinFolds[String.fromCharCode(c)]
        : null;
    if (latin != null) {
      if (pendingSpace && out.isNotEmpty) out.write(' ');
      pendingSpace = false;
      out.write(latin);
      continue;
    }
    if (c == 0x200C) c = 0x20; // zero-width non-joiner: a word break
    if (isArabicScriptLetter(c) || _isLatinLetter(c) || _isDigit(c)) {
      if (pendingSpace && out.isNotEmpty) out.write(' ');
      pendingSpace = false;
      out.writeCharCode(c);
    } else {
      pendingSpace = true;
    }
  }
  return out.toString();
}

/// The script a folded word is written in.
enum Script { arabic, latin, digits, mixed, none }

/// The script of [normalized] text, judged from its letters.
Script scriptOf(String normalized) {
  var arabic = 0;
  var latin = 0;
  var digits = 0;
  for (final c in normalized.runes) {
    if (isArabicScriptLetter(c)) {
      arabic++;
    } else if (_isLatinLetter(c)) {
      latin++;
    } else if (_isDigit(c)) {
      digits++;
    }
  }
  if (arabic > 0 && latin > 0) return Script.mixed;
  if (arabic > 0) return Script.arabic;
  if (latin > 0) return Script.latin;
  if (digits > 0) return Script.digits;
  return Script.none;
}
