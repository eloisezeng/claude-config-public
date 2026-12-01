---
name: a-reported-not-reproduced-lane-reads-as-a-duplicate
description: A lane filed as REPORTED-and-not-reproduced names a cause nobody owns, so every later sighting of the symptom reads as a fresh flake and files its own lane — search the ledger by the SYMPTOM's artifact before filing, and treat an unreproduced diagnosis as a hypothesis to test first, not as a weaker duplicate
scope: global
metadata:
  type: feedback
---

An open lane whose body says "REPORTED by <someone>, NOT yet reproduced" is not a weak lane.
It is frequently the **right answer, written down early and never tested**.

Nothing about such a lane presents itself as an answer, though.
The next session meets the symptom as a red test or a flake, searches for its own vocabulary rather than the artifact's, and files a new lane.
Measured in `your-other-project`: one defect in the worker's shutdown produced **six lanes over 26 days**, and the FIRST one — `2026-10-28-tsx-sigkills-worker-before-drain-releases-lease` — named the exact cause and proposed the exact fix that eventually shipped.
The five that followed each re-derived a different wrong mechanism, and two of them proposed probes that would have confirmed their own wrong reading.

**Why:** a cause recorded without a reproduction has no owner and no artifact, so it cannot be distinguished from a guess, while each later sighting arrives with a fresh CI log that looks like evidence for a fresh investigation.

**How to apply:**

- **Search the ledger by the SYMPTOM's artifact, not by your own diagnosis.** The failing test's path, the assertion's text, the launcher's script name. `grep -ril '<test path>' ~/.claude/ops/lanes/` finds a lane written in somebody else's vocabulary; a search for your hypothesis does not.
- **Read an unreproduced diagnosis as the first hypothesis to TEST, before forming your own.** It costs one reproduction and it is right often enough to be the cheapest step available. The reproduction is also what the lane was missing.
- **When you do close such a family, write the cause into EVERY member**, and say for each one which of its hypotheses was wrong and why its proposed probe would not have separated them. A lane closed with a bare pointer teaches nothing to the session that already read the wrong mechanism.
- **A diagnosis that no test can fail is the thing to fix.** All six lanes argued over "a real defect or a test reading too early", and none of them could settle it, because the launcher's own report named the wrong process.

Related: [[ops-lane-ledger]] · [[grep-the-ledger-for-the-artifact-not-your-lane]] · [[a-signal-to-a-cli-wrapper-is-not-a-signal-to-the-program]] · [[an-intermittent-failure-is-a-rate-not-an-environment]]
