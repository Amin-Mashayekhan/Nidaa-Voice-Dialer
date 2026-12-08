/// Rules about phone numbers that need no operating system.
library;

import 'package:dialer_core/src/contacts/contact.dart';

/// The digits of [number], with Persian and Arabic digits made Latin and a
/// leading "+" kept. Spaces, dashes and brackets go.
String dialableDigits(String number) {
  final folded = number.runes.map((c) {
    if (c >= 0x0660 && c <= 0x0669) return 0x30 + c - 0x0660;
    if (c >= 0x06F0 && c <= 0x06F9) return 0x30 + c - 0x06F0;
    return c;
  });
  final out = StringBuffer();
  for (final c in folded) {
    final ch = String.fromCharCode(c);
    if ('0123456789*#'.contains(ch)) {
      out.write(ch);
    } else if (ch == '+' && out.isEmpty) {
      out.write(ch);
    }
  }
  return out.toString();
}

String _digitsOnly(String number) =>
    dialableDigits(number).replaceAll(RegExp('[^0-9]'), '');

/// Whether [a] and [b] reach the same line: the same digits, or the same
/// last nine digits when one is written with a country code and the other
/// with a trunk prefix ("+98 912 ..." and "0912 ...").
bool samePhoneNumber(String a, String b) {
  final x = _digitsOnly(a);
  final y = _digitsOnly(b);
  if (x.isEmpty || y.isEmpty) return false;
  if (x == y) return true;
  const tail = 9;
  if (x.length < tail || y.length < tail) return false;
  return x.substring(x.length - tail) == y.substring(y.length - tail);
}

/// The phones of one contact with duplicates removed. A primary entry wins
/// over a plain one; otherwise the first wins.
List<PhoneEntry> dedupePhones(List<PhoneEntry> phones) {
  final kept = <PhoneEntry>[];
  for (final phone in phones) {
    final at = kept.indexWhere((k) => samePhoneNumber(k.number, phone.number));
    if (at < 0) {
      kept.add(phone);
    } else if (phone.primary && !kept[at].primary) {
      kept[at] = phone;
    }
  }
  return kept;
}

/// Whether [number] must go to the system's own dialer instead of being
/// called directly (plan, 8-3): emergency numbers, and codes with "*" or "#".
///
/// [platformSaysEmergency] is the system's own answer where it has one.
/// Without it a careful rule stands in: three digits or fewer is special.
/// The rule is also applied when the system says no, because a short code
/// is never a contact's ordinary number.
bool isSpecialNumber(String number, {bool? platformSaysEmergency}) {
  if (platformSaysEmergency ?? false) return true;
  final dialable = dialableDigits(number);
  if (dialable.contains('*') || dialable.contains('#')) return true;
  final digits = _digitsOnly(number);
  return digits.length <= 3;
}

/// [text] with every Persian or Arabic digit made Latin. Used for display
/// in a number field that is always left-to-right.
String latinDigits(String text) => String.fromCharCodes(
  text.runes.map((c) {
    if (c >= 0x0660 && c <= 0x0669) return 0x30 + c - 0x0660;
    if (c >= 0x06F0 && c <= 0x06F9) return 0x30 + c - 0x06F0;
    return c;
  }),
);
