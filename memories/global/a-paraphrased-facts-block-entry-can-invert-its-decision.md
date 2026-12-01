---
name: a-paraphrased-facts-block-entry-can-invert-its-decision
description: A `<verified_environment_facts>` entry you SUMMARISE from a recorded decision can state the opposite of it, so the lens obeying the block files exactly the finding the block existed to prevent — quote the decision's own sentence, and hand the reviewer the input class for which the rule's stated bound is UNSATISFIABLE
metadata:
  type: feedback
  scope: global
---

The facts block is the one part of a review prompt a lens treats as ground truth, so an entry that
paraphrases a decision carries whatever the paraphrase says, not what the decision says. A summary
written from memory of the rule, rather than copied from the rule, is where the inversion gets in.

**Measured 2026-11-20/21** on a three-lens panel over a counting-rule change. The product owner's
decision read: "the anchor is the earliest beat `tap - k * eightCount` with `k >= 0` maximal subject
to the result staying `>= anchorBeat`; a tap BELOW `anchorBeat` gives `k = 0` and her own beat." My
facts block entry, written to settle that exact asymmetry, said instead: "she may TAP inside the
stub, and the count may not START there" — the opposite of the decision's second clause. The
correctness lens came back with a `high` at confidence 0.99 titled "Stub taps bypass the anchorBeat
lower bound", recommending the code advance such a tap FORWARD to the first beat at or above
`anchorBeat`, which would put her "1" on a beat she never tapped. Its own citation named the spec
line one line above the sentence that decides the case.

Two rules follow, and the second is the one with teeth:

- **Derive the block from the artifact; never hand-copy it.** A copied block lags by exactly the
  decisions the current round made, which are the ones most likely to be filed as defects. Measured
  2026-11-27 on a one-lens confirming pass: the arc's prompt generator held a hand-pasted copy of the
  subject's format decisions that stopped at F-13 while the subject's docstring had reached F-19, so
  the lens would have been handed nothing about the six decisions the previous round had just taken,
  including the three that round's own fixes introduced. The same block still reported the selftest at
  246 checks against a measured 338, and listed the reviewed files from a hand-typed list. The repair
  is mechanical and cheap: re-extract the decisions from the docstring with the regex the subject
  itself uses, measure the selftest line by RUNNING it, and take the file list from `git diff
  --name-only`. A fact a generator can compute is a fact it must compute.

- **Quote, never summarise.** Paste the decision's own sentence into the facts block and attribute it
  (`CONTEXT.md`, **Phrase**, 2026-11-20). Then re-read each entry against the source BEFORE launching,
  because a block entry is a claim about a document you can check in one `git show`.
- **Name the class for which the bound is unsatisfiable.** A rule phrased as an optimisation under a
  constraint ("the earliest X subject to `X >= B`, with `k >= 0` maximal") has an input class where no
  admissible `k` satisfies the constraint at all, and the document resolves it in a separate sentence.
  A reviewer reads the constraint as a universal invariant and files the resolved case as a defect.
  Hand it that class by name, with the decided answer, or buy the finding every round.

The disposition for such a finding is `intentional`, not `reviewer was wrong`: the FACT it reports is
true, only its direction is settled against it. Discharge it with three measurements — the decision's
own words, that the behaviour is UNCHANGED from the review base (so the diff neither introduced nor
widened it), and a test that pins the decided branch in both directions with a mutant proving that
test can fail. Then fix the GLOSSARY in the same commit, because the lens read the universal clause
the way the next human will.

Related: [[a-contradiction-finding-frames-a-false-binary]] is the sibling shape, where the document
genuinely lacks the term that keeps both halves; here the document had it and my prompt overwrote it.
[[an-inherited-environment-fact-is-a-stale-measurement]] is the same block failing the other way.
