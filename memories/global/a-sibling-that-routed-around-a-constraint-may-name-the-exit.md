---
name: a-sibling-that-routed-around-a-constraint-may-name-the-exit
description: A sibling build that shipped beside a constraint reads as proof the constraint need not be lifted; read its own headers, because its authors usually wrote the exit down
metadata:
  type: feedback
scope: global
---

When you are deciding whether to widen a core abstraction or ship beside it, an existing sibling
that already shipped beside it reads as the decisive precedent: it worked, nobody widened
anything, so widening is unnecessary. That inference is backwards often enough to check every
time, and the check is cheap — **grep the sibling's own source for the authors' recorded intent
before treating its existence as a design argument.**

The cost a sibling paid to route around a constraint is evidence ABOUT the constraint, not a
licence to pay it again. A second shell, a second manifest, a second token layer and a second
install are what the detour cost, and a detour taken once is not a pattern.

**Why:** measured 2026-11-28 on `your-org/your-extension-project`. A your-project Template needed nine Building Blocks
against a six-member closed union enforced in a shared JSON Schema, and a sibling exercise timer
had just shipped a webcam, a drawn overlay, audio and a per-video data document as a separate
extension under `examples/`, widening nothing. Read as a precedent it said "ship beside". Read as
source it said the opposite: `grep -rn 'Building Block candidate'` returned **five** files whose
headers carry that literal phrase, and `grep -rln 'site-agnostic'` four more, so nine of nineteen
modules were deliberately written in a liftable lower layer. One file, `lib/constants.js`, even
recorded WHY it could not live in the engine — it ships as classic scripts with no build step and
so cannot import the engine's TypeScript — which is a fact about the shell that sibling chose and
evaporates the moment the lower layer moves inside. The owner's own written decision then settled
it in the same direction, and an independent Codex critique named reopening the question as the
single largest cost driver of the arc.

**How to apply:** before arguing from a sibling's existence, run two greps over it — one for the
project's own vocabulary for the destination ("Building Block candidate", "candidate", "should
live in", "move this to") and one for the layering claim ("site-agnostic", "pure", "no DOM") — and
count the hits. Then look for the sibling's recorded reason for being separate and ask whether
that reason survives the move; a mechanical reason (no build step, no shared runtime, a different
release channel) usually does not. Then check the owner's settled decisions, because a question
that feels architectural is often already answered there, and a paraphrase of such a decision can
state its opposite — quote it verbatim. Record the answer as a non-negotiable premise rather than
an option, since leaving it open as a branch is what costs the rounds.

This is the inverse of [[a-codebase-may-have-rejected-your-fix-in-writing]]: there the tree
records a rejection of the move you are about to make, here it records an endorsement. Both live
in the sibling that took the decision rather than in the file you are reading, both are invisible
to the typecheck and the tests, and both are prose a reviewer starting from the symptom never
reaches. Related: [[necessity-gate-searches-the-whole-repo]], because this is what the necessity
gate's "nothing exists" is really asking, and [[an-inherited-environment-fact-is-a-stale-measurement]].
