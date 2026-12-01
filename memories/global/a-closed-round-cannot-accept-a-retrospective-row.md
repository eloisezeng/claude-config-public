---
name: a-closed-round-cannot-accept-a-retrospective-row
description: an append-only ledger with a close operation admits nothing afterwards, so work registered late leaves a downstream gate unsatisfiable with no override — register at launch
metadata:
  type: feedback
  scope: global
---

Register work with its ledger AT LAUNCH, never after it finishes.
An append-only ledger that has a `close` operation refuses every later row for a closed period by design, and the gate downstream of it is the one that discovers the omission — at which point the honest row can no longer be filed where it belongs and the gate has no override.

**Why:** the close is what makes the period's accounting trustworthy, so admitting a late row would seal a period over work no artifact accounted for.
That property is correct and is the reason the gate is worth having; it also means the cost of launching work outside the scheduler is not paid at launch, when it looks free, but at the gate, by whoever is trying to ship.

**How to apply:** launch every reviewed/measured job through the scheduler that ledgers it (`loop.py run --track T --round N --kind K -- <cmd>`), so the row exists before anything can close.
When you inherit the omission, do not reach for the two routes that look available and are not: recording into the closed round is refused outright, and a `one-off`-style track accepts the row but is explicitly never accounted, so the gate still refuses.
MEASURE FIRST, because the notice may be a FALSE POSITIVE and the retro track would then invent a period to account for work already accounted: the gate names FILES it found in the directory, not rows it failed to find, so ask whether the rows already exist (`jobs.jsonl` carried a `kind: review` row per track, one with `party: codex`) and hash the files it names against the ledger's own copies (measured 2026-11-27: three loose `*.verdict.json` at an arc's top level were byte-identical by sha256 to the ledger's three under `verdicts/`, so they were the lens runner's output, not three unledgered reviews — moving them to `runner-output/` with a README recording the identity turned the refusal into CONVERGED).
Only when the rows genuinely do not exist, file them on a purpose-named parallel track (`<track>-retro`), let each artifact's own NAME carry its true period, put the reason in the row's note, and say in the shipping artifact that you did it — a workaround that is legible is a different thing from one that is hidden.
Keep the real track's period count honest rather than inventing a period that never happened.
Read the close's OWN OUTPUT before running it, not after: `close-round` prints the UNLEDGERED notice and offers `review record` as its remedy at the exact moment the close has made that remedy impossible, so the advisory arrives one step too late by construction.
Never read the close's EXIT CODE as its reason: `already CLOSED` and a genuine gate refusal both exit 5, so re-running a close to find out whether a period is closed answers the same number for "this already succeeded" and "a requirement refuses" — read the TEXT, and treat a successful close's own printed verdict line as the only positive evidence that it landed (measured 2026-11-26: three tracks all exit 5, all three because they were already closed, while an inherited lane said a requirement was refusing them).
Related: [[a-precondition-guard-cannot-gate-the-last-step]] — the same shape one level up, where the artifact a merge requires is obtainable only by closing everything.
