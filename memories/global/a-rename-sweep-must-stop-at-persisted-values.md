---
name: a-rename-sweep-must-stop-at-persisted-values
description: a vocabulary sweep's exemption bucket holds more than wire FIELD names — a persisted VALUE, a recorded artifact's keys and a guard's forbidden literal each break differently, and only one of the three is caught by the typecheck
metadata:
  type: feedback
  scope: global
---

A rename sweep's exemption bucket is not just "the field names that cross the wire". Three other
kinds of occurrence must not move, and each announces itself differently.

**A persisted VALUE diverges from every NAME around it.** A discriminant string that lands inside
something the product stores — a fingerprint, a cache key, a saved stamp — keeps its old spelling
while the type, the fields and the helpers around it all rename. The honest result looks wrong:
`interface PartedSource { kind: "phrased" }`. Write the reason on that line, because the next sweep
will otherwise "finish the job" and silently invalidate every stamp already saved (measured:
`countReadingKey` returned `` `${reading.kind}:…` `` into a value `hydrateState` persists, whose own
docstring named discarding the dancer's progress as the harm it exists to prevent). The typecheck
cannot see this one at all: the only thing that caught it was a test comparing a HASH, where the
expectation had been rewritten and the product had not.

**A recorded artifact's keys record a past spelling.** A golden produced at a named base commit, or
a stored mutant snippet, is evidence rather than source. Exempt the whole file and move its READERS
back to the recorded key, with a comment saying the file describes a commit. Renaming inside it
makes the artifact stop describing what was measured.

**A negative assertion naming the RETIRED word is INVERTED, not broken.** A sweep rewrites the
forbidden literal itself, so `not.toContain("Phrase")` becomes `not.toContain("Part")` and the test
now forbids the exact word the screen is meant to say. It still compiles and still runs; it fails
only because the product is now correct. Name a forbidden literal by its ROLE (`"P" + "hrase"`,
with a comment) so a later sweep cannot reach it.

**How to apply:** make the sweep a total function over tokens — every distinct token is mapped or
named in an exemption bucket, and an unclassified token FAILS the run rather than being guessed at
in either direction. Then reconcile both sides by name and publish the counts, because a sweep this
size can only be believed with its arithmetic attached (measured on one 209-file tree: 6,163
occurrences before; 6,086 in scope and 77 in two recorded artifacts; all 6,086 inside a matched
token and none outside one; 4,831 rewritten, 1,249 exempt, **0 unclassified** — and three guards
keyed on the old spelling surfaced, one per kind above, each fixed in the CODE rather than by
widening the guard).

Decide the wire boundary in WRITING before the first edit. Where a type is named for the wire record
it adapts, keep the whole record in one spelling — a type whose name disagrees with all of its own
field names is worse than one that agrees — and let a bare parameter or local name rename, since no
consumer can see a binding.

[[a-user-facing-string-matched-by-identity-is-a-wire-value]] ·
[[moving-an-answer-to-a-new-field-leaves-the-old-guards-reading-unanswered]] ·
[[deleting-a-fields-last-writer-leaves-its-readers-live]]
