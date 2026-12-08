import 'package:meta/meta.dart';

/// The kind of a phone number, as the address book labels it.
enum PhoneLabel { mobile, home, work, other, custom }

/// One phone number of a contact.
@immutable
class PhoneEntry {
  const PhoneEntry({
    required this.number,
    this.label = PhoneLabel.other,
    this.customLabel,
    this.primary = false,
  });

  /// As saved: may hold spaces, dashes, a leading + or a * or #.
  final String number;
  final PhoneLabel label;

  /// The user's own label when [label] is [PhoneLabel.custom].
  final String? customLabel;

  /// The number the user marked as the default for this contact.
  final bool primary;

  @override
  bool operator ==(Object other) =>
      other is PhoneEntry &&
      other.number == number &&
      other.label == label &&
      other.customLabel == customLabel &&
      other.primary == primary;

  @override
  int get hashCode => Object.hash(number, label, customLabel, primary);

  @override
  String toString() => 'PhoneEntry(${label.name}${primary ? ', primary' : ''})';
}

/// A contact that has at least one phone number.
///
/// Held only in memory. Neither the name nor a number is ever written to
/// disk or to a log (plan, 6, T4 and 9).
@immutable
class Contact {
  Contact({
    required this.key,
    required this.name,
    required List<PhoneEntry> phones,
    List<String> altNames = const [],
    this.starred = false,
  }) : phones = List.unmodifiable(phones),
       altNames = List.unmodifiable(altNames);

  /// A key that survives edits of the contact: Android's `LOOKUP_KEY`, a
  /// vCard `UID`, or the position in the imported file. The only thing the
  /// app ever stores about a contact.
  final String key;

  /// The display name.
  final String name;

  /// Other names of the same person: nickname, phonetic name.
  final List<String> altNames;

  final List<PhoneEntry> phones;
  final bool starred;

  /// The numbers, the primary one first, otherwise as saved.
  List<PhoneEntry> get phonesPrimaryFirst {
    final primary = phones.where((p) => p.primary);
    final rest = phones.where((p) => !p.primary);
    return [...primary, ...rest];
  }

  @override
  bool operator ==(Object other) =>
      other is Contact &&
      other.key == key &&
      other.name == name &&
      other.starred == starred &&
      _listEquals(other.altNames, altNames) &&
      _listEquals(other.phones, phones);

  @override
  int get hashCode => Object.hash(
    key,
    name,
    starred,
    Object.hashAll(altNames),
    Object.hashAll(phones),
  );

  // No name or number here: toString may end up in a log.
  @override
  String toString() => 'Contact(key: $key, phones: ${phones.length})';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
