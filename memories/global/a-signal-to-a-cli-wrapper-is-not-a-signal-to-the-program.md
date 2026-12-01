---
name: a-signal-to-a-cli-wrapper-is-not-a-signal-to-the-program
description: A launcher that spells its program through a CLI wrapper (tsx, npx, ts-node, nodemon, concurrently) and signals the launched pid is signalling the WRAPPER, which relays on its own short deadline and then SIGKILLs — so every graceful-shutdown contract downstream is void, and the launcher's own "it drained and exited" is a statement about the wrapper's pid
scope: global
metadata:
  type: feedback
---

A CLI wrapper is a **process**, not a flag.
`tsx foo.ts`, `npx foo`, `ts-node foo.ts`, `nodemon`, `concurrently` each run the real program in a CHILD and sit in front of it.
A launcher that records the pid it spawned has recorded the wrapper's, and a trap that signals that pid signals the wrapper.

The wrapper then relays the signal **on a deadline of its own choosing and kills what it is holding**.
tsx 4.22.4's `relaySignalToChild` (`dist/cli.mjs`) awaits a 30 ms acknowledgement from the child over an IPC pipe, forwards the signal, awaits another 30 ms, and sends `SIGKILL`.
The acknowledgement is sent by `dist/preflight.cjs`'s hidden handler, **from inside the child's own event loop** — so a program busy at shutdown cannot send it and is killed 60 ms in, by a wrapper nobody chose as the shutdown policy.

Every graceful-shutdown contract downstream is then void: a platform `kill_timeout`, a drain step, a trap, a lease release, a flush.
Each one is correct and each one is unreachable.

**Why:** the signal path has a process in it that the launch line does not look like it added, and that process's 60 ms deadline silently outranks the 10 s the rest of the system agreed on.

**How to apply:**

- **Spell a long-lived program's launch so there is no wrapper.** `node --import tsx ./app.ts`, not `./node_modules/.bin/tsx ./app.ts`. One process, and the signal reaches the handler. Measured 2026-11-23, 20 runs each: a `.ts` child with a `SIGTERM` handler, blocked in 200 ms chunks, ran its own handler **0 of 20** times under the wrapper and **20 of 20** under `node --import tsx`.
- **Read a launcher's "it drained and exited" as naming the pid it waited on.** Under a wrapper that pid is the wrapper's, so a `kill -0`-based `wait_until_gone` returning proves the WRAPPER is gone and says nothing about the program. An elapsed time far below the drain budget ("exited after 1 steps of 0.1s" against a 10 s budget) is the tell: that is the wrapper following its killed child out.
- **Suspect this first when a drain, flush or lease release fails only under load.** Whether the loop happens to be busy at the instant the signal lands is the machine's business, so a deterministic defect presents as a flaky test. Prove the cure on the mechanism — block the loop for many multiples of the relay deadline and assert the handler ran, with the wrapper spelling as the control arm — never on the flaky test's pass rate.
- **A wrapper kept deliberately needs a reason per service.** A stateless front end holding no lease loses nothing to a `SIGKILL`; the one service with something to drain is the one that must not have a wrapper.

Related: [[a-resource-freed-only-on-the-success-path-hangs-on-failure]] · [[an-intermittent-failure-is-a-rate-not-an-environment]] · [[a-low-rate-flakes-cure-is-proved-on-a-deterministic-upstream-observable]] · [[probe-the-argv-the-process-runs]]
