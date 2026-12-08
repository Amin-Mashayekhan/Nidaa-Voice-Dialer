# Architecture

## Three layers, one direction

```
app (runner, platform glue)  ──►  dialer_lib (Flutter: screens, state)  ──►  dialer_core (pure Dart)
```

- **dialer_core** has no Flutter, no I/O and no clock. Everything in it is a
  function of its inputs, so it is tested exhaustively with `dart test`:
  text normalisation, the matcher, vCard parsing, phone-number rules, the
  call-flow state machine, and the settings/memory file formats.
- **dialer_lib** holds the screens and the controllers. It talks to the
  operating system only through the interfaces in
  `src/platform/services.dart` (speech, permissions, address book, contacts
  file, SIMs, calls, document store, clock). Each has an in-memory fake, so
  all of the app's behaviour is tested without a device. It has no
  dependency with native code.
- **app** builds the real services for the platform it runs on and calls
  `runDialer`. It is the only place that knows which platform this is.
  Screens ask `PlatformCapabilities` what exists, never the platform's name.

## The call flow

`DialerFlow.next(state, event, config) → (state, effects)` is a pure state
machine (`dialer_core/lib/src/flow/dialer_flow.dart`). Phases:

```
Idle ─MicPressed→ Listening ─Heard→ Matching ─MatchReady→ ShowingResults / NoMatch
                     └─ListenFailed→ ListenError
ShowingResults ─ContactTapped→ Confirming (the contact is read again)
   → ChoosingNumber (several numbers) → CheckingPermission → LoadingSims
   → ChoosingSim (several SIMs) → Calling → Idle (placed) / CallFailed
Special numbers, no call permission, web/desktop → the number opens in the phone app
```

`DialerController` (dialer_lib) runs the effects against the services and
feeds the answers back as events. Rules it adds: one retry when the
recogniser is busy; searches are coalesced (a newer one replaces a waiting
one; the flow drops answers for old request ids); leaving the app cancels
listening.

The promise "no call without a tap" is a property of `DialerFlow` alone and
is checked by a property test over random event sequences.

## The matcher

For each heard guess (the recogniser gives up to five):

1. **Normalise**: Arabic/Persian letter variants folded (ي ى ئ→ی, ك→ک,
   ة→ه, أ إ→ا …), diacritics removed, ZWNJ → space, digits → Latin, Latin
   lower-cased with accents removed.
2. **Strip command words** ("زنگ بزن به", "اتصل ب", "call") and try the
   reading with and without honorifics ("آقای", "دکتر", "Dr").
3. **Phonetic key** per word: Persian/Arabic and Latin spellings meet in one
   alphabet of consonants and long vowels (a, i, u); short Latin vowels
   dropped; و/ی read as v/y or u/i by position.
4. **Score**: each heard word against a vocabulary of all contact words
   (built once per address book; each distinct heard word compared once),
   with a weighted Damerau–Levenshtein distance (cheap vowel and
   near-consonant substitutions) and Jaro–Winkler for same-script words.
   A contact's score is its word coverage; whole-name comparison is used
   only when the word counts differ, and pruned when it cannot win.
5. **Rank**: score, then starred, then how often you called them, then name.

Tuning data and numbers: [decisions/0003](decisions/0003-matcher-tuning.md).

## Saved data

| Document | Content | If damaged or from a newer version |
|---|---|---|
| `settings` | language, theme, speech choice and language, notices accepted (version and time), desktop contacts-file path | set aside under another name; defaults used; the person is told |
| `memory` | call counts by contact key (max 2,000) | dropped; only the order of equal results changes |

Both are JSON with `formatVersion: 1`, written whole (temp file + rename on
disk; localStorage on the web), one writer each, writes in order.

## Threads

On Android and desktop the index and searches run in a long-lived isolate
(`IsolateMatchWorker`); in the browser and in tests they run inline. The
Android side reads the address book on a background thread and runs the
recogniser on the main thread.
