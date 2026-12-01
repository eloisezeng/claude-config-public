---
name: a-rejection-assertion-over-a-resource-acquiring-call-hangs
description: A test asserting that a resource-acquiring call REJECTS hangs instead of reddening when the refusal is removed, because the call resolves and nothing releases what it took
metadata:
  type: feedback
scope: global
---

A case written as `await assert.rejects(() => boot(config), /refusal/)` is a correct assertion and a BROKEN mutant detector.
When the refusal under test is removed, the call does not reject — it SUCCEEDS, and a success acquires things: a bound socket, an open database handle, a timer, a child process.
Nothing in the case releases them, because the case never expected to reach a success, so the runner stays alive until its own timeout and the verification reports a hang rather than a named failure.

**Why:** a hang is the one failure shape that carries no assertion text, so it tells the reader nothing about which rule stopped holding. Worse, it is slow enough that a seat under time pressure restores the mutant and records SURVIVED or simply does not re-run it, so the case that exists to pin the refusal is never proved to pin it. Measured 2026-11-30 in `your-extension-project`: a mutant removing `boot`'s ADR 0003 refusal ran past a 120-second budget with no output; after the repair the same mutant failed in 2 ms and named the case.

**How to apply:** bind the call's result and release it when it happens, so the mutant fails loudly:

    let booted: Booted | null = null;
    await assert.rejects(async () => { booted = await boot(config, deps); }, /refusal/u);
    if (booted !== null) await booted.close();

Sweep the class by the SHAPE, not by the subject: every `assert.rejects` / `expect(...).rejects` whose callee acquires a socket, a file handle, a pool, a browser or a child has it, and a green suite is blind to all of them because the happy path never runs. This is the test-side face of [[a-resource-freed-only-on-the-success-path-hangs-on-failure]], and it needs its own sweep because the production-side fix does not reach it: the handle is acquired inside the call and the test, not the function, is what fails to release it.

Arming a mutant without a hard timeout is what lets this cost a whole window — put `timeout <n>` in front of every mutant run, so a hang is reported as a hang in seconds rather than discovered by a stalled seat.
