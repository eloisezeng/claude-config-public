---
name: a-sweep-inside-the-products-own-era-cannot-exercise-a-formulas-dead-term
description: A property sweep drawn from the range the product actually runs in leaves every term that is a NO-OP in that range unexercised, so the mutant deleting it survives a sweep with a real oracle — pick the sweep from the formula's OWN breakpoints, not from the subject's operating range, and name which term each added span was added to reach
metadata:
  type: feedback
scope: global
---

An oracle does not make a sweep adequate: the SPAN does, and a span taken from the
product's own operating range is the one span guaranteed to miss whatever is inert there.

Measured 2026-11-30 building R-413's calendar-day rule for your-extension-project.
`_day_number` is Hinnant's `days_from_civil`, and the selftest property-tested it against
`datetime.date.toordinal()` — a genuine oracle, not a hand-written table — over 800 days
from 2024-02-01, a span chosen because it crosses two month ends, a year end and a leap day.
The mutant deleting `- year_of_era // 100` **survived**, exit 0, every row green.
The reason is arithmetic: `year_of_era` is `year - era * 400`, so it is below 100 for every
year from 2000 to 2099, `// 100` is 0 for all of them, and the term is a no-op for the
product's entire lifetime. A second sweep of 6,552 days crossing 1900, 2000, 2100 and 2300 —
2000 a leap year, the other three not — killed it, exit 1 naming 5,293 disagreeing days.

The procedure this fixes:

- Derive the sweep from the FORMULA's breakpoints (every divisor, modulus, clamp and
  special case), never from the dates, sizes or versions the product will see. A term whose
  divisor is 100 needs two centuries; one whose divisor is 400 needs two of those.
- Write beside each added span the TERM it was added to reach, so a later edit that shrinks
  the sweep for speed can see what it is retiring.
- A term the product's own range cannot reach is still worth keeping, because the
  difference is only cancelled while the range holds; what is not acceptable is calling it
  verified. Mutate every term, then read which spans killed which.
- This generalises past dates: a size sweep inside one order of magnitude cannot see a
  quadratic term, a version sweep inside one major cannot see a major-version branch, and a
  money sweep under one currency's smallest unit cannot see a rounding term.
