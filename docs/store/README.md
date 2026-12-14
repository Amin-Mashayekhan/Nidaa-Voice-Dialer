# Store and legal texts: owner checklist

All files here are drafts. They state only the facts you gave. Review them (the privacy policy with a lawyer) before publishing.

## Files

- `store/listing-en.md`, `listing-fa.md`, `listing-ar.md`: name, tagline, short and full descriptions, permission reasons, Google Play data safety answers, what's new.
- `../legal/privacy-policy-en.md`, `-fa.md`, `-ar.md`: the public privacy policy.

## Where the texts go

- Cafe Bazaar and Myket: use the Persian listing (and the English or Arabic one if the store has those languages). Paste each permission line from "Permissions and why" into the permission-reason fields. Put the privacy policy in the store's privacy field and also inside the app.
- Google Play (maybe later): use the short and full descriptions, the "Data safety answers" for the Data safety form, and a public web address that serves the privacy policy.
- Public web address for the privacy policy: host the three policy files as web pages and use that address in the stores. GitHub Pages of this repository can serve them (see docs/release/automatic-releases.md).

## Checklist

1. Fill in every `[OWNER: ...]` placeholder below, in all three languages of each file.
2. Have a lawyer review the privacy policy, especially the "Children" section and the speech-service wording.
3. Check the short descriptions are still 80 characters or fewer in each store after any edits.
4. Remove the "Draft for the owner..." line from each privacy policy when it is final.
5. Make sure the in-app privacy notice matches the policy text.
6. Decide how to tick Google Play's Data safety form for the system speech service (draft notes are in each listing).

## Placeholders used

- `[OWNER: date]` (privacy policies, effective date)

Filled from the developer's details (also in `packages/dialer_lib/lib/src/app/project_info.dart`):
publisher name, website (the GitHub repository), contact email and Telegram, hosting (GitHub).
- `[OWNER: add any age statement the stores or your lawyer require]` (privacy policies, section 7)
- `[OWNER: confirm how to tick the Play form for the system speech service, with a lawyer's help]` (listings, data safety section; the Persian and Arabic listings carry the same note in their own language)
