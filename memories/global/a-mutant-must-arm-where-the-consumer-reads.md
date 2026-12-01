---
name: a-mutant-must-arm-where-the-consumer-reads
description: A mutant can fail to prove anything four ways — the consumer reads a GENERATED copy, the anchor occurs several times and a positional edit hits the wrong one, the anchor lands in a COMMENT the comparison strips, or it is armed at a LAYER the consumer does not read through, where it kills at the leaf and survives one layer up with zero failing assertions — and "did not change the answer" is byte-identical to "never reached the code"; prove the arming in the artifact the consumer loads, build a prohibition test through the COMPOSITION the production path calls, derive the target from the subject, and require the mutant to MOVE before reading its verdict
scope: global
metadata:
  type: feedback
---

A mutation run reports SURVIVED for two reasons that look identical in its output: the tests are weak, or **the mutant never reached the code under test**.
A harness's MISARMED state only covers the anchor not matching *inside the file it edited*; it cannot know that file is not the one the consumer loads.

So before believing any SURVIVED, name the artifact the consumer actually reads and confirm the mutation is in THAT one.
Where a build step sits between them, mutate the source and re-run the generator inside the copy — or mutate the generated artifact directly.
A mutant whose arming is unproved is not evidence about the test; it is no measurement at all.

**Why:** reviewing PR 76 in `your-university_scheduler` I stripped ME's `deptIn:["ACM"]` / `minNumber:100` from `public/requirements.json` in a scratch copy and ran the browser test against it with `SITE_ROOT`. Exit 0, 43 PASS, 2 s — a clean SURVIVED that would have been written down as a weak test. The page loads `public/data.js`, generated from `requirements.json` by `scripts/rebuild_data_js.py`; the mutant was in a file nothing read. Re-armed through the generator in the copy, the same mutant killed the test in 2 s: exit 1, seven named failures. The test was never weak.

This is `[[enumerate-the-transforms-between-authoring-and-use]]` pointed at a mutation harness — the artifact that ACTS is not the one you AUTHORED — and the reason it is worth its own entry is the direction of the error: that class usually makes a guard read GREEN when something is broken, and here it made a mutation run read SURVIVED when nothing was. Both are a fail-open, and this one arrives wearing the costume of a finding about your tests.

**A second route to the same fail-open: the anchor occurs more than once, and a positional edit hits the wrong one.**
Where the string you mutate appears several times in the file, `text.replace(anchor, '')` edits the FIRST occurrence, which is a coin flip about whether it belongs to the thing under test.
The file changes, so every cheap signal says the mutant armed; no fault appears, so the output is indistinguishable from a guard that does not work.
Derive the target from the SUBJECT instead — search backwards from the code under test, or forwards from its name — and raise a named MISARMED error rather than returning an unchanged file, because a mutant that silently no-ops is worse than one that throws.

**Why:** closing a gap in `your-other-project`'s workflow-wiring guard, I cut `GH_TOKEN` from an alarm step with a forward `replace`. `fly-deploy.yml` carries four such lines and the first two belong to pre-existing freeze-interlock steps, so the mutant edited a line the guard has no opinion about and reported SURVIVED. Only the PAIRED assertion caught it: the same mutant applied to the other workflow was killed, and one of two identical mutants surviving is a fact about the mutant, never about the test. Searching backwards from the first `ci-alarm.mjs` invocation fixed it, since a step's `env:` block precedes its `run:` block.

**A third route, and the one that costs a GATE: the anchor lands in a region the comparison strips by design.**
A control inside a gate — "mutate one token of a file the comparator just called EQUAL, and require the comparator to see it" — takes its anchor by `indexOf(name)`, and the first occurrence of a name in a source file is very often a COMMENT about it.
An executable comparison strips comments, so the mutant moves the bytes and not the token stream, the two streams stay identical, and the control reports **the subject broken** rather than its own mutant unarmed.
That direction is worse than SURVIVED, because it does not weaken a verdict, it VOIDS a correct one: a gate that prints "the comparator is blind, the measurement is void" stops a merge that every real measurement cleared.
Prove ARMED before reading the verdict (require the stream to MOVE, and raise MISARMED when it does not), and keep the accidental case as a deliberate SECOND control — a comment-only mutant that the comparator must call EQUAL, which is the declared blindness asserted on purpose.

**Why:** closing the reviewed-head gate on `your-university_scheduler` PR #90, `identity.mjs`'s CONTROL 1 anchored on `termAbroad` in `public/calendar-panel.js`, whose first occurrence is a block comment at line 342. The control printed `comparator says equal = true <-- COMPARATOR IS BLIND, the measurement is void` over a comparator that, once the mutant hit the identifier at line 353, correctly saw a single changed character. Two halves now: `1a` mutates every occurrence of the identifier and requires both ARMED and seen; `1b` rewords the comment and requires EQUAL.

The same check pays for itself the other way round: confirm the generated artifact is in sync with its source first (regenerate and diff for byte-identity), because that is also the gate on whether what ships matches what the source says. Related: `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`, `[[verify-claims-against-artifacts]]`, `[[never-arm-a-fault-in-an-auto-syncing-tree]]`.

**A fourth route, and the only one where the mutant arms perfectly and still proves nothing: it is placed at a LAYER the consumer does not read through.**
When you add a test to forbid one specific change, build its expectations through the composition the production path CALLS, never through the leaf function that change happens to live in.
A logical mutation usually has more than one placement, and a test anchored at the leaf kills it there while the identical mutation one layer up survives with zero failing assertions.
The tell is that the mutant is "the same change" in your head and a different line in the file, so a single kill reads as the prohibition being enforced.

**Why:** fixing a guard's CI timeout in `your-other-project` (PR #652), I cut a whole-tree AST scan's cost and added an arm to keep a documented prohibition enforceable — a raw-text pre-filter that would blind the guard to an escaped spelling (`'outreach\x5fmerged'` cooks to the hunted literal while the source does not contain it).
I armed that pre-filter inside the leaf scanner and it was killed, so I recorded the prohibition as executable.
The counter-party review pointed out that my expectations came from the leaf while the tree sweep reads through a `laneLiteralSitesByFile` composition.
Armed one layer up — `byFile.set(file, source.includes(LITERAL) ? scan(...) : [])` — the same pre-filter left the file at **exit 0 with zero failing assertions**: the guard went quiet on the escaped spelling and nothing said so.
Routing the expectations through the composition killed it, and the before/after of that one mutant is the whole measurement of the fix.

A corollary worth its own line, because it is the half no output assertion can reach: where two settings of a parameter provably agree on every input — here `ts.createSourceFile`'s `setParentNodes`, verified identical across all 2,823 tracked files — the agreement is what makes the cheap one safe and also what makes which-one-ran invisible.
No assertion over the scan's results can observe it, and asserting the default constant beside the call leaves the expensive one restorable one layer up with everything green.
Make the parameter REQUIRED so the compiler censuses every call site, pass it explicitly, and have one arm inject a recording wrapper and assert the value actually handed over, with a scan COUNT beside it so the reading cannot pass vacuously.
A spy is the obvious route and may simply not be available: `vi.spyOn(ts, 'createSourceFile')` throws `Cannot redefine property`, so the shape has to change instead — `[[encode-the-invariant-in-the-shape-not-another-guard]]`.
