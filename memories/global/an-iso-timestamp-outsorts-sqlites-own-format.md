---
name: an-iso-timestamp-outsorts-sqlites-own-format
description: An ISO-8601 fixture timestamp compares GREATER than SQLite's datetime('now') format because 'T' > ' ', so a staleness test written that way can never see "old"
metadata:
  type: reference
  scope: global
---

SQLite's `datetime('now')` yields `2026-11-02 22:51:00` — a SPACE between date and time.
`new Date().toISOString()` yields `2026-11-02T22:51:00.000Z` — a `T` in that position.
SQLite compares TEXT timestamps lexicographically, and `'T'` (0x54) sorts above `' '` (0x20), so an
ISO-formatted value compares GREATER than every `datetime('now', '-N minutes')` bound regardless of
the instant it names.

Measured 2026-11-02: a fixture row seeded with `createdAt: new Date(Date.now() - 35*60_000).toISOString()`
read as FRESH against `created_at > datetime('now', '-30 minutes')`, so the test asserting that a
stale reservation is ignored could not have failed — the fixture, not the code, decided the answer.

**How to use this.** Write a fixture timestamp with the database's OWN function and pass an OFFSET
rather than a formatted string: `created_at = datetime('now', '-' || ? || ' minutes')`.
The general shape is that a comparison is only as good as the two values' FORMATS agreeing, so when
a freshness or ordering test passes, check that the fixture could have made it fail —
[[a-guard-must-be-satisfiable-not-just-failable]].
