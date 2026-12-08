/// Reads an address book exported as a vCard file (.vcf), versions 2.1, 3.0
/// and 4.0. This is how contacts reach the app on the web and on desktops,
/// where there is no address book the app may read: the person exports
/// their phone's contacts and opens the file.
///
/// Android exports version 2.1 with non-Latin text in quoted-printable
/// UTF-8, split over lines that end in "=". Other tools fold long lines by
/// starting the next one with a space. Both are handled.
library;

import 'dart:convert';

import 'package:dialer_core/src/calls/phone_number.dart';
import 'package:dialer_core/src/contacts/contact.dart';

/// The most contacts read from one file. The design is tested up to 20,000
/// (plan, assumption F2); a file beyond this is cut, and the caller says so.
const int maxVCardContacts = 50000;

/// What reading a vCard file gave.
class VCardResult {
  const VCardResult(
    this.contacts, {
    required this.skipped,
    required this.truncated,
  });

  /// Contacts that have a name and at least one number.
  final List<Contact> contacts;

  /// Cards that had no name or no number.
  final int skipped;

  /// Whether the file held more than [maxVCardContacts] cards.
  final bool truncated;
}

class _Property {
  _Property(this.name, this.params, this.value);
  final String name;
  final Map<String, List<String>> params;
  final String value;

  bool hasType(String type) {
    final upper = type.toUpperCase();
    final types = params['TYPE'] ?? const [];
    return types.any((t) => t.toUpperCase() == upper) ||
        params.containsKey(upper);
  }
}

/// Splits [text] into logical lines: unfolds continuation lines and joins
/// quoted-printable soft breaks.
List<String> _logicalLines(String text) {
  final physical = text
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  final lines = <String>[];
  var joiningQp = false;
  for (final line in physical) {
    if (joiningQp && lines.isNotEmpty) {
      final last = lines.removeLast();
      lines.add(last.substring(0, last.length - 1) + line.trimLeft());
    } else if ((line.startsWith(' ') || line.startsWith('\t')) &&
        lines.isNotEmpty) {
      lines.add(lines.removeLast() + line.substring(1));
    } else {
      lines.add(line);
    }
    final current = lines.last;
    joiningQp =
        current.endsWith('=') &&
        current.toUpperCase().contains('QUOTED-PRINTABLE');
  }
  return lines;
}

_Property? _parseLine(String line) {
  // The value starts at the first ':' that is not inside a quoted parameter.
  var inQuotes = false;
  var colon = -1;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (c == '"') inQuotes = !inQuotes;
    if (c == ':' && !inQuotes) {
      colon = i;
      break;
    }
  }
  if (colon <= 0) return null;
  final head = line.substring(0, colon).split(';');
  var name = head.first.toUpperCase();
  final dot = name.lastIndexOf('.');
  if (dot >= 0) name = name.substring(dot + 1); // "item1.TEL"
  final params = <String, List<String>>{};
  for (final param in head.skip(1)) {
    final eq = param.indexOf('=');
    if (eq < 0) {
      // vCard 2.1: a bare type such as "CELL" or "PREF".
      params.putIfAbsent('TYPE', () => []).add(param.toUpperCase());
      continue;
    }
    final key = param.substring(0, eq).toUpperCase();
    final values = param
        .substring(eq + 1)
        .replaceAll('"', '')
        .split(',')
        .map((v) => v.trim())
        .where((v) => v.isNotEmpty);
    params.putIfAbsent(key, () => []).addAll(values);
  }
  var value = line.substring(colon + 1);
  final encoding = (params['ENCODING'] ?? const []).map((e) => e.toUpperCase());
  if (encoding.contains('QUOTED-PRINTABLE')) {
    value = _decodeQuotedPrintable(value);
  } else if (encoding.contains('B') || encoding.contains('BASE64')) {
    return null; // a photo or other binary: not needed
  }
  return _Property(name, params, value);
}

String _decodeQuotedPrintable(String value) {
  final bytes = <int>[];
  var i = 0;
  while (i < value.length) {
    final c = value[i];
    if (c == '=' && i + 2 < value.length) {
      final hex = int.tryParse(value.substring(i + 1, i + 3), radix: 16);
      if (hex != null) {
        bytes.add(hex);
        i += 3;
        continue;
      }
    }
    bytes.addAll(utf8.encode(c));
    i++;
  }
  return utf8.decode(bytes, allowMalformed: true);
}

/// Splits a structured value on unescaped [separator].
List<String> _splitValue(String value, String separator) {
  final parts = <String>[];
  final current = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final c = value[i];
    if (c == r'\' && i + 1 < value.length) {
      final next = value[i + 1];
      current.write(next == 'n' || next == 'N' ? ' ' : next);
      i++;
    } else if (c == separator) {
      parts.add(current.toString());
      current.clear();
    } else {
      current.write(c);
    }
  }
  parts.add(current.toString());
  return parts;
}

/// A plain text value with its escapes undone.
String _text(String value) =>
    _splitValue(value, '\u0000' /* never a separator */).first.trim();

PhoneLabel _labelOf(_Property p) {
  if (p.hasType('CELL') || p.hasType('MOBILE')) return PhoneLabel.mobile;
  if (p.hasType('HOME')) return PhoneLabel.home;
  if (p.hasType('WORK')) return PhoneLabel.work;
  return PhoneLabel.other;
}

bool _isPreferred(_Property p) {
  if (p.hasType('PREF')) return true;
  final pref = p.params['PREF'];
  return pref != null && pref.contains('1');
}

/// Reads every card in [text].
VCardResult parseVCards(String text) {
  final contacts = <Contact>[];
  var skipped = 0;
  var truncated = false;
  List<_Property>? card;
  var index = 0;
  for (final line in _logicalLines(text)) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    final upper = trimmed.toUpperCase();
    if (upper == 'BEGIN:VCARD') {
      card = [];
      continue;
    }
    if (upper == 'END:VCARD') {
      if (card != null) {
        index++;
        if (contacts.length >= maxVCardContacts) {
          truncated = true;
        } else {
          final contact = _contactOf(card, index);
          if (contact == null) {
            skipped++;
          } else {
            contacts.add(contact);
          }
        }
      }
      card = null;
      continue;
    }
    if (card == null) continue;
    final property = _parseLine(trimmed);
    if (property != null) card.add(property);
  }
  return VCardResult(contacts, skipped: skipped, truncated: truncated);
}

Contact? _contactOf(List<_Property> card, int index) {
  String? fullName;
  String? structuredName;
  String? uid;
  final alt = <String>[];
  final phonetic = <String>[];
  final phones = <PhoneEntry>[];
  for (final p in card) {
    switch (p.name) {
      case 'FN':
        fullName = _text(p.value);
      case 'N':
        final parts = _splitValue(p.value, ';').map((s) => s.trim()).toList();
        final family = parts.isNotEmpty ? parts[0] : '';
        final given = parts.length > 1 ? parts[1] : '';
        final middle = parts.length > 2 ? parts[2] : '';
        final prefix = parts.length > 3 ? parts[3] : '';
        structuredName = [
          prefix,
          given,
          middle,
          family,
        ].where((s) => s.isNotEmpty).join(' ');
      case 'NICKNAME':
        alt.addAll(
          _splitValue(
            p.value,
            ',',
          ).map((s) => s.trim()).where((s) => s.isNotEmpty),
        );
      case 'X-PHONETIC-FIRST-NAME' ||
          'X-PHONETIC-MIDDLE-NAME' ||
          'X-PHONETIC-LAST-NAME':
        final value = _text(p.value);
        if (value.isNotEmpty) phonetic.add(value);
      case 'UID':
        uid = _text(p.value);
      case 'TEL':
        var number = _text(p.value);
        if (number.toLowerCase().startsWith('tel:')) {
          number = number.substring(4);
        }
        if (dialableDigits(number).replaceAll('+', '').isEmpty) continue;
        phones.add(
          PhoneEntry(
            number: number,
            label: _labelOf(p),
            primary: _isPreferred(p),
          ),
        );
    }
  }
  final name = (fullName?.isNotEmpty ?? false)
      ? fullName!
      : (structuredName ?? '');
  if (name.isEmpty || phones.isEmpty) return null;
  if (phonetic.isNotEmpty) alt.add(phonetic.join(' '));
  return Contact(
    key: (uid?.isNotEmpty ?? false) ? 'uid:$uid' : 'vcf:$index',
    name: name,
    altNames: alt.where((a) => a != name).toList(),
    phones: _onePrimary(dedupePhones(phones)),
  );
}

/// At most one number is primary: the first one marked so.
List<PhoneEntry> _onePrimary(List<PhoneEntry> phones) {
  var seen = false;
  final out = <PhoneEntry>[];
  for (final p in phones) {
    final keep = p.primary && !seen;
    if (keep) seen = true;
    out.add(
      PhoneEntry(
        number: p.number,
        label: p.label,
        customLabel: p.customLabel,
        primary: keep,
      ),
    );
  }
  return out;
}
