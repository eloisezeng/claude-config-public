---
name: a-concurrency-row-resting-on-microtask-order-reddens-elsewhere
description: A test that starts two operations with Promise.all and asserts the READ,READ,WRITE,WRITE outcome is pinning an ordering it never armed, so it fails in an unrelated branch's CI; arm the interleaving with a barrier plus a deadline and give the other ordering its own row.
metadata:
  type: feedback
scope: global
---

A row that starts two operations together (`Promise.all([op(x), op(x)])`) and asserts the outcome of ONE interleaving is an ORDER PIN wearing a behaviour claim's clothes.
Its determinism usually rests on a COMMENT — "this await is genuinely async, so both calls finish their read before either reaches its write" — which is a claim about microtask ordering and not a property of the code.
Under the other ordering the "wrong" answer is the CORRECT one, so the row reddens for a tree that behaves perfectly, and it does so in whichever branch happens to be in CI when the scheduler differs: the file is byte-identical to the default branch's, so the author of that branch cannot have caused it and cannot reproduce it (measured: 620 local runs, 300 quiet and 320 under eight parallel streams, 0 failures, against 1 of 1 on CI).

ATTRIBUTE IT FIRST by hashing the files the failing assertion READS — not the whole diff — against the default branch: identical bytes end the attribution question outright.

THE FIX IS TO ARM THE INTERLEAVING, never to re-run until green.
Wrap the shared dependency so the FIRST write waits until every read has returned, and give that barrier a DEADLINE whose rejection NAMES itself ("the barrier was never reached: 2 of 3 reads arrived within 2000 ms"), because an unmet barrier otherwise becomes a hang and a hang reports nothing — prove the deadline with a control that demands one read too many and times the failure.

ARMING IT RETIRES THE OTHER ORDERING'S ONLY COVERAGE, which is the half that is easy to miss: the old row was accidentally the only place the completed-first ordering was ever exercised, so write that ordering its own explicit row (`op` then `op`, asserting the refusal and that it mints nothing) in the same change — `[[a-new-first-guard-retires-the-old-ones-coverage]]`.

TWO TRAPS MET INSIDE THE FIX, both general:

- A FAKE THAT BRANDS ITS OBJECTS refuses a hand-built stand-in. A D1 fake marks every prepared statement with a symbol its `batch()` requires, so a wrapper object carrying four plausible methods is rejected with "batch() takes prepared statements from prepare()". Wrap with a `Proxy` over the real object and intercept only the properties you count: a proxy forwards symbols by construction.
- A NEW BLOCK IN A SHARED-FIXTURE FILE MOVES A SIBLING'S COUNT. Where each block counts live rows for one subject over a window of its own, a row your block leaves live lands inside a LATER block's window (a row issued at `base + 50 days` is `>= base` for any later block whose base is below it) and that block's `expected 0, got 1` reads as your defect. Seed a subject nothing else names — `[[a-fixture-selected-by-name-prefix-is-re-pointed-by-a-new-sibling]]`.
