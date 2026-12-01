---
name: a-test-awaiting-its-subjects-promise-detects-a-defect-by-hanging
description: A row that awaits a promise only the subject can settle detects a broken subject by HANGING, not failing, and the summary's tell is `fail 0` with `cancelled N` — repair it by DELETING the promise handle so the hang is unwritable, draining the microtask queue and judging the recorded answer instead, never by adding a runner bound
scope: global
metadata:
  type: feedback
---

The shape is the ordinary one, and it reads as careful:

    const done = subject.ask(...).then((answer) => { seen.push(answer); });
    return { seen, done };
    // ... in each row:
    await first.done;
    assert.deepEqual(first.seen, ["unreachable"]);

`done` settles **only if the subject answers**.
A subject that stops answering therefore does not fail the row, it suspends it, and the row's assertion never runs at all.

**The tell is in the summary, and it reads as a quieter run rather than a weaker one.**
`fail 0` beside `cancelled N` means no assertion failed and only a runner bound ended the run — the same family as `[[a-mutant-whose-effect-is-a-skip-survives-every-row]]`.
Read the REASON under each row, not the mark: a cancelled row's reason is `'test timed out after Nms'`, never an `AssertionError`.
Measured 2026-11-30 in your-extension-project: the mutant emptying an injected-clock deadline's body gave `tests 10 · pass 7 · fail 0 · cancelled 3` under a deliberate `--test-timeout=20000`, and the project's own script is `node --test "test/unit/**/*.test.ts"` with no `--test-timeout` at all, where node's default is NO timeout — so under the script that actually runs those rows the same mutant wedges for ever. It did: the battery for that very finding sat on it until a 900-second wrapper killed it.

**Do not reach for the bound first.**
A `--test-timeout` turns the hang into a red that still measures the machine (`[[wall-clock-ceilings-measure-the-machine]]`), and a repository-wide bound is a separate sweep, not this row's repair.

**Where the clock is INJECTED, a settle needs no wall-clock wait.**
Drain the microtask queue once — `new Promise((r) => { setImmediate(r); })`, which runs after every pending microtask — and judge the array the resolver writes into.
The assertion that already followed the await is strictly STRONGER than the await: it asserts the caller settled AND with what, and it can also assert the caller has NOT settled yet, which no await can express at all.

**DELETE the promise handle; do not leave it unread.**
Converting the awaits while keeping `done` on the helper leaves the next row a handle to await, which reintroduces the class with no diff line to point at.
Removing it makes the hang *unwritable* rather than merely absent — `[[encode-the-invariant-in-the-shape-not-another-guard]]`.
Count the sites before you start: one such file had ELEVEN await sites across ten rows, and the mutant that exposed the class reached only three of them, so fixing the reported instances would have left eight live (`[[fix-the-class-not-the-reported-instance]]`).
After: every mutant killed by a named `AssertionError` with `cancelled 0` and no `--test-timeout`, in under a millisecond each.

The harness half of this — bounding and reporting a wedge rather than sitting inside it — is `[[a-mutant-can-wedge-a-suite-instead-of-reddening-it]]`, which defers exactly this test-side repair to its own piece of work.
