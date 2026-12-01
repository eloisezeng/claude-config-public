---
name: a-deliberately-red-branch-handed-forward-reads-as-a-defect
description: Committing a reproduction before its fix leaves a red branch whose authorship only you know, and a dispatched successor is told to merge on green and reads an inherited red as someone else's breakage
metadata:
  type: feedback
scope: global
---

Reproducing a defect end to end BEFORE fixing it is the house rule, and committing that reproduction is what makes it survive a handoff.
It also leaves the branch RED with no artifact saying who made it red or why, and the next reader is the worst possible one: an unattended successor whose injected system prompt MANDATES merging on green.

Two failure directions, and the second is the expensive one.
The successor cannot merge, which is correct and self-correcting.

**Say it in THREE places, because each reaches a different reader at a different moment.**
The COMMIT MESSAGE, which is what a `git log` reader sees and the only one that travels with the branch.
The brief's FIRST paragraph, above the done-check, because a successor reads the top before it reads the order of work.
A live `SendMessage` after dispatch, because a handoff FILE cannot outrank a SYSTEM PROMPT — `[[successor-inherits-a-contradicting-system-prompt]]`.
Put the red's authorship, its measured output, and "do not weaken the assertion to get a green" in all three; name the measurement, not just the verdict, so the successor can tell its own run apart from yours.

The dispatch OBJECTIVE is a fourth place worth spending words on: it is injected as the seat's task line, so phrase it as "turn the committed RED reproduction green", never as "implement X" — the objective is the one string that is impossible for the successor to skip.

**Write the reproduction's own premise assertions as a separate, earlier expectation.**
A reproduction that fails at its premise is indistinguishable from one that fails at its subject on every mechanical signal, and the premise is the half most likely to be wrong, because it encodes the product's formatting rather than its behaviour (measured: a selection line read `Your "1" is at 0:02.00` against an expected `0:02`, so the first run never reached the reproduction at all — and the failure message, read in full, was itself the proof that the premise held).

Related: `[[an-inflight-verification-dies-with-its-seat]]` is the sibling case — a verification still RUNNING is not transferable, while a committed red one is, which is the reason to pay for the commit.
