---
name: one-control-proves-only-the-sweeps-in-its-own-population
description: "A test file holding several absence sweeps over DIFFERENT populations needs a control inside each one — a single control reddens only its own sweeps, and the partial red reads as a success"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

When one file holds several absence sweeps and they are scoped to different populations, arm a control inside EACH population. One control proves only the sweeps whose population it lands in, and the sweeps it cannot reach stay green and read as proven.

**Why the gap is invisible.** The partial result looks like a success, not like an incomplete control. A control that reddens most of the file produces a long list of correctly-named failures, which is exactly what a sound control looks like; the cases that stayed green read as "scoped tightly enough not to be disturbed" rather than as "never tested". Nothing in the output distinguishes the two, because a green case under a control is indistinguishable from a green case under no control at all. This is the population form of the pattern-class rule in [[absence-needs-a-probe-that-could-see-presence]]: that rule asks whether the control mutates the dimension the probe depends on, and this one asks whether it lands in the SET the probe reads.

**Measured 2026-11-29.** A test file carried six absence sweeps over three populations: four over the tracked sources of all three packages, one over the SERVER's sources alone, and one over a directory that does not exist yet. A control armed by hand in one extension source reddened exactly four cases, each with its own named message — and the two scoped to the server's population and the view directory stayed GREEN, correctly, because the control was not in either set. They needed their own control: a comment in a server source plus a staged file in the absent directory, which reddened exactly those two and left the other four green. A seat arming only the first control would have shipped two unproven cases reading green, and the four correctly-named failures beside them would have made the file look thoroughly verified.

**How to apply.** Before arming anything, list each sweep's population as a set and group the sweeps by it; the count of distinct populations is the count of controls you owe. Arm them one group at a time rather than all at once, so each case's redness is attributable to exactly one control. Read the per-case split as the evidence: for each control, the cases that reddened are the ones it proved, and every case still green after every control is an unproven case, not a tightly-scoped one. Where a population is a directory that does not exist, or any set derived from version control, the control has to enter that set the way the product would — a staged file for a `git ls-files` population, since an untracked scratch file is outside it and proves nothing.
