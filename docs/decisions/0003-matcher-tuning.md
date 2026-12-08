# 0003 — Matcher design and tuning

**Status:** accepted (2026-12-08)

## Data

Invented, no real person (plan, M1/M2), made by `seed/tool/gen_reference.py`
and checked by `seed/tool/check_reference.py`:

- `seed/reference/contacts_m1.json`: 550 contacts — Persian, Persian typed
  with Arabic keyboard letters, Finglish in several spellings, Arabic,
  English, multi-part names, honorifics, near-duplicates.
- `seed/reference/pairs_m2.json`: 401 pairs "what a recogniser might give →
  the right contact": homophone misspellings, dropped syllables, first or
  last name only, command words in three languages, Persian saved / Latin
  heard, reversed order, prefixes, nicknames, and 42 cases whose right
  answer is "nobody".

## Result (test `matcher_test.dart`, run on every CI build)

| Measure | Plan's bar | Now |
|---|---|---|
| Right contact in the top 5 | ≥ 95% | **99.2%** (356/359) |
| Right contact first | ≥ 80% | **96.9%** (348/359) |
| "Nobody" gives no result | ≥ 90% | **95.2%** (40/42) |

Known misses (accepted, listed by `dart run tool/tune_matcher.dart --misses`):
three Finglish spellings far from the saved Persian name, and two "nobody"
cases ("سلام", "hello") that resemble a short name.

## Speed

Desktop, AOT (`tool/bench_matcher.dart`): 5,000 contacts — index 268 ms,
search median 45.7 ms; 20,000 contacts — search median 394 ms. In the JIT
test run: 135 ms and 377 ms. The plan's target is 100 ms for 5,000 contacts
on a phone; **phone timing is not measured yet** (manual checklist). If a
low-end phone is too slow at 20,000 contacts, the plan's suggested trigram
prefilter is the next step; it is not built.

## Choices made while tuning (each fixed measured misses)

- Honorifics are optional: both readings are tried.
- و and ی are consonants at word start, after a vowel or before ا; vowels
  otherwise. ع and ء are skipped.
- The vowel "a" costs 0.3, i/u 0.5, near consonants (b/p, t/d, k/g/q, s/z …)
  0.6, the glides u/v and i/y 0.5.
- "th" and "dh" are not merged (they split common Finglish names wrongly).
- The endings «ایی» and their Latin spellings become one key.
- Whole-name comparison only when the heard and saved word counts differ,
  with a length factor; pruned when it cannot beat the current floor.
- Threshold 0.80 for spoken and typed queries alike.
