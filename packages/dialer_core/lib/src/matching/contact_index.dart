import 'package:dialer_core/src/contacts/contact.dart';
import 'package:dialer_core/src/text/command_phrases.dart';
import 'package:dialer_core/src/text/normalize.dart';
import 'package:dialer_core/src/text/phonetic_key.dart';
import 'package:dialer_core/src/text/similarity.dart';
import 'package:meta/meta.dart';

/// Every distinct word of every name in the address book, folded and keyed
/// once. Names refer to words by position, so a search compares each heard
/// word with each distinct word once, not with every name that uses it.
@immutable
class WordVocabulary {
  const WordVocabulary._(this.words, this.keys, this.keyWeights, this.scripts);

  final List<String> words;
  final List<String> keys;
  final List<double> keyWeights;
  final List<Script> scripts;

  int get length => words.length;
}

class _VocabularyBuilder {
  final Map<String, int> _ids = {};
  final List<String> _words = [];

  int idOf(String word) => _ids.putIfAbsent(word, () {
    _words.add(word);
    return _words.length - 1;
  });

  WordVocabulary build() {
    final keys = [for (final w in _words) wordKey(w)];
    return WordVocabulary._(
      List.unmodifiable(_words),
      List.unmodifiable(keys),
      List.unmodifiable([for (final k in keys) keyWeight(k)]),
      List.unmodifiable([for (final w in _words) scriptOf(w)]),
    );
  }
}

/// One name of a contact, prepared for matching.
@immutable
class IndexedName {
  const IndexedName._({
    required this.folded,
    required this.script,
    required this.wordIds,
    required this.joined,
    required this.joinedKey,
    required this.joinedKeyWeight,
  });

  final String folded;
  final Script script;

  /// The words of the name, as positions in the [WordVocabulary].
  final List<int> wordIds;

  /// The folded name without spaces: «عبد الله» and «عبدالله» are one.
  final String joined;

  /// The sound-alike key of [joined], and its weight.
  final String joinedKey;
  final double joinedKeyWeight;
}

/// A contact with its names prepared for matching.
@immutable
class IndexedContact {
  const IndexedContact._(this.contact, this.names, this.sortKey);

  final Contact contact;

  /// The display name, the other names, and each of them without titles.
  final List<IndexedName> names;

  /// For a stable alphabetical order between equal scores.
  final String sortKey;
}

/// The address book prepared for matching. Built once per change of the
/// address book, never changed afterwards, replaced as a whole. Lives only
/// in memory.
class ContactIndex {
  ContactIndex._(this.entries, this._byKey, this.vocabulary);

  /// Builds the index of [contacts]. Contacts without a number or without a
  /// name that has a letter are left out; of two with the same key, the
  /// first is kept.
  factory ContactIndex.build(Iterable<Contact> contacts) {
    final vocabulary = _VocabularyBuilder();
    final entries = <IndexedContact>[];
    final byKey = <String, IndexedContact>{};
    for (final contact in contacts) {
      if (contact.phones.isEmpty || byKey.containsKey(contact.key)) continue;
      final folds = <String>{};
      for (final name in [contact.name, ...contact.altNames]) {
        final folded = normalizeText(name);
        if (folded.isEmpty) continue;
        folds.add(folded);
        final plain = withoutHonorifics(folded);
        if (plain != null) folds.add(plain);
      }
      if (folds.isEmpty) continue;
      final names = <IndexedName>[
        for (final folded in folds) _indexName(folded, vocabulary),
      ];
      final entry = IndexedContact._(
        contact,
        List.unmodifiable(names),
        normalizeText(contact.name),
      );
      entries.add(entry);
      byKey[contact.key] = entry;
    }
    return ContactIndex._(
      List.unmodifiable(entries),
      Map.unmodifiable(byKey),
      vocabulary.build(),
    );
  }

  static IndexedName _indexName(String folded, _VocabularyBuilder vocabulary) {
    final words = folded.split(' ');
    final keys = [for (final w in words) wordKey(w)];
    return IndexedName._(
      folded: folded,
      script: scriptOf(folded),
      wordIds: List.unmodifiable([for (final w in words) vocabulary.idOf(w)]),
      joined: words.join(),
      joinedKey: keys.join(),
      joinedKeyWeight: keyWeight(keys.join()),
    );
  }

  static final ContactIndex empty = ContactIndex.build(const []);

  final List<IndexedContact> entries;
  final Map<String, IndexedContact> _byKey;
  final WordVocabulary vocabulary;

  int get length => entries.length;
  bool get isEmpty => entries.isEmpty;

  Contact? contactByKey(String key) => _byKey[key]?.contact;
}
