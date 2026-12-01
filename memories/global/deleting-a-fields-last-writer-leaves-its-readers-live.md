---
name: deleting-a-fields-last-writer-leaves-its-readers-live
description: Removing the last code that WRITES a persisted field does not make its readers dead — the deployed population still holds values the previous version wrote, so every branch reading the field stays reachable and deleting it silently changes behaviour for exactly the users no test represents
metadata:
  type: feedback
scope: global
---

Deleting a feature deletes its WRITERS.
It does not delete the values those writers already wrote.

Anything the product persisted outside the build — `localStorage`, a saved document, a database column, a cached blob, a serialized preference — survives the deploy that removed the code which set it.
So the branches that READ that field remain reachable, and their only remaining population is the users who ran an earlier version.
Those users are invisible to the compiler, to every unit fixture that constructs state through the deleted setter, and to every end-to-end run that starts from an empty store.

The consequence runs both ways, and the second direction is the expensive one:

- **The reading branch is live code that reads as dead.** Nothing in the tree calls the setter any more, so a reviewer, a coverage report and a dead-code pass all agree it can be deleted. A review lens will file it, confidently, as a leftover.
- **Deleting the field silently changes behaviour for the saved population alone.** It is not a crash and not a red test. It is the old value quietly ceasing to apply, which looks to that user like the product forgetting what they chose.

What to do, in order:

1. Before deleting a field, name every READER and ask which of them can be reached from the PERSISTED blob rather than from a setter. The hydrate or load path is where to look, and it usually reads the field defensively, off an untyped record, which is why no type error points at it.
2. Keep the field and keep those branches. Record WHY in the code, at the reader, naming the population: a comment that says "no code writes this any more" without saying "and a saved blob still can" is the comment that gets the field deleted next quarter.
3. Reach the branch in a test FROM a saved blob, not from the deleted setter. That test is the only artifact that can tell the live branch from the dead one, and it is also the discharge for the review finding you should expect.
4. Where the field genuinely must go, that is a MIGRATION of the saved population, not a deletion — and a load-time migration has its own hazard, since it can move a row into a population a later rule destroys: see [[a-load-time-migration-can-move-a-row-into-a-deleted-population]].

Measured 2026-11-23, removing a playback-time practice-window editor from a Next.js app: the three reducer cases that wrote `windowOwner: "dancer"` were deleted, and `hydrateState`'s `ownerOf` still read the field off the persisted blob with `v === "dancer" || v === "lesson" ? v : "unknown"`.
Every browser that had run an earlier build could still hold a dancer-set window that had to keep overriding the lesson's.
Deleting the field would have handed exactly those dancers the lesson's window back, with a green suite, a clean typecheck and no reader anywhere in the tree to point at.

Related: [[a-pure-decision-with-no-caller-passes-every-test]] is the mirror image — a WRITER with no reader — and the same census answers both, run in the other direction.
[[a-validated-write-surface-has-an-unvalidated-sibling]] is the habit of enumerating every writer of a FIELD, which is the step this rule depends on.

## When the READERS go too, the deletion's own proof is the dispatcher's fall-through

Step 4's other ending is that the feature is retired outright, readers included. That change has no test
that fails without it by default — the suite gets SMALLER, because the rows that pinned the capability are
deleted with it, and a shrinking green suite proves nothing
([[a-dead-code-deletions-green-suite-measures-nothing]] is the general form).

Two things make it provable, and both are cheap:

1. **The shared dispatcher keeps one discriminating observable.** Wherever a reducer, router or
   change-key mapper turned the retired key into something, it now falls through to "nothing". Assert
   exactly that, keyed on the retired name, and the old code fails the row. This is the test that fails
   without the deletion, and it is the only one.
2. **Re-point the deleted writer's incidental vehicles; never delete them with it.** A test that called
   the retired setter to make the store write *something* — to prove a change is reported once, that an
   unsubscribe stops it, that a throwing listener stops neither the write nor the next listener — has a
   subject that has nothing to do with the retired feature. Deleting it retires that unrelated coverage with
   no diff line conceding anything. The tell is the suite's own count: read it before and after and account
   for the difference by NAME.

A completion gate for such a removal must grep the DECLARATION's syntax, never the bare name, or the
comment recording why the thing was deleted makes the gate unsatisfiable —
[[a-gate-grepping-a-literal-forbids-naming-it-once]].

Measured 2026-11-30, retiring a browser extension's three-way model picker whose control had already been
deleted: 1010 unit tests became 1005, and the five were the proof. The row that did fail under the old code
was `changeFromKey("your-extension-project.model", "smart") === null` in the foreign-write mapper, and two change-event tests
that had used `chooseModel` purely as a way to make the store write were re-pointed at a surviving writer
rather than dropped.
