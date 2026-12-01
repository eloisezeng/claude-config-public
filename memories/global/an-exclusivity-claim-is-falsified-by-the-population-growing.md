---
name: an-exclusivity-claim-is-falsified-by-the-population-growing
description: A comment claiming "the only X in this table" is a claim about every OTHER member, so any merge that grows the table falsifies it with no diff line, no compiler census and no test
metadata:
  type: feedback
scope: global
---

A claim quantified over a SHARED artifact's population — "the one row here whose only killer is a browser case", "the only caller that does X", "the single exemption" — is not a claim about the thing you wrote.
It is a claim about every other member, and every other member is somebody else's to add.
A merge that grows the population therefore falsifies it silently: there is no diff line on your sentence, no compiler census, and no test that reads prose, so the claim ships reading exactly as it did when it was true.

**Write the claim about YOUR member and bound it.**
Say "the only MEASURED killer", then name in the next sentence what you did not measure and why — one more sibling's verdict costs a run nobody has paid for, and saying so is cheaper and more honest than buying four.
The bound is the part a later reader needs, because the unbounded form reads as a census.

**Measured (2026-12-01, your-extension-project wave-3 G5).**
I added one mutation row and wrote "the one row in this table whose ONLY killer is a browser case."
Between writing it and merging, `origin/main` grew the table from 182 rows to 193 and added THREE more rows naming a browser suite, so by the time my sentence landed it asserted something about four rows I had never armed.
`mutate.py --selftest` passed at every step and so did all sixteen verification legs: nothing mechanical can see this, because the defect is in a comment's quantifier.
The repair was one word — "only MEASURED killer" — plus a paragraph naming the four rows and saying their browser-exclusivity is unmeasured here.

Same mechanism as [[a-ratchet-lands-into-a-tree-that-kept-growing]] with a different subject: there a lowered limit meets members authored against the old one, here a universal sentence meets members authored after it.
Related: [[a-report-states-facts-not-confessions]] for keeping the corrected claim rather than narrating the correction, and [[counting-a-set-is-not-classifying-it]] for the sibling error of letting a measured count carry an unmeasured kind.
