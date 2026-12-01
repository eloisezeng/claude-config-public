---
name: wiring-an-unimported-module-conscripts-every-hook-it-requires
description: Connecting a module nothing imported to a production surface silently demands a real producer for every required hook it takes, and a no-op callback satisfies the compiler
metadata:
  type: feedback
scope: global
---

A review finding of the shape "this module has ZERO production importers" prescribes a remedy that
reads as pure plumbing — one payload field, one handler, three lines at the call site — and that
step list is written from the DATA the module needs, never from the BEHAVIOUR it takes.
A module built to be mounted takes both: facts, and hooks for the presses it draws.
The facts have an obvious producer, which is why the remedy names them.
Each hook is a CLAIM that some writer exists, and nothing in the finding, the types or the suite
checks that claim: the module's own harness supplies every hook as a counter in an array, which
compiles, passes and proves the surface draws — so the hook reads as wired everywhere it is read.

Census every required hook's WRITER before wiring, by asking the production layer for the method,
not the module for its signature.
Measured on `your-extension-project` PR 195's `lifecycle#2`: `mountUnreadableRecords` had three required facts and
one required `remove` hook; the facts all had worker-side producers, and R-511's removal had NO
implementation anywhere — no method of `ExtensionStore` removed an unreadable record, and the e2e
harness faked the press with `removed.push(removed.length + 1)`.
Wiring to the step list as handed over would have drawn a visibly dead "Remove them" button, and
a `() => {}` there types, lints and tests exactly like the real thing.

So the honest fix is wider than the prescribed one, and it is still the fix: build the missing
writer, in the SAME commit, derived from the existing reader rather than decided a second way
(the removal reused the sentence's own scan, because "remove only the records the sentence
counted" IS that scan's `keep unread` set).
Record the deviation where the next reviewer reads it — the commit body and the handoff's decided
exceptions — because a round-2 lens sees a store method and a protocol row in a diff whose finding
asked for plumbing, and files the scope as a defect.
[[an-inherited-remedy-rests-on-a-field-you-have-not-counted]] ·
[[a-pure-decision-with-no-caller-passes-every-test]]
