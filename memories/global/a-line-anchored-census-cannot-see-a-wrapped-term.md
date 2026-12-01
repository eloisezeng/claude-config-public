---
name: a-line-anchored-census-cannot-see-a-wrapped-term
description: A rename census built on `grep` reads one line at a time, so the retired term written across a wrap is absent from it — the guard reports a confident PASS with an exact approved count per file while the uses it exists to catch sit in the comments it just read.
metadata:
  type: feedback
scope: global
---

A rename guard's census is almost always `grep` — it is the rule the spec wrote down, and running
that command verbatim is what keeps the guard and the document from drifting.
`grep` reads ONE LINE at a time.
A two-word term wrapped across a line break therefore matches nothing, in either half, and the
census reports zero for the file.
This is worse than an ordinary miss, because the guard around it is rigorous: it holds an exact
approved count and an approving class for every file that keeps the old word, refuses when a
count moves in either direction, and prints `PASS N occurrences in M files, every one approved`.
That sentence is true and is also a claim about single lines only.

Measured 2026-11-30 in `your-extension-project`. The 2026-11-28 sweep and `scripts/check-vocabulary.py` had both
declared the rename done, and the guard passed at `origin/main` with 50 approved occurrences in
13 files. Two uses had survived every run of it since:
`extension/src/blocks/strip.ts:10` held `"four Building\n// Blocks"` and `scripts/formats.py:874`
held `"a Template's Building\n    Blocks"`.
Neither was a persisted value, an identifier or a quotation — both were ordinary prose that the
sweep would have renamed had it seen them — and one had gone FALSE about the document it cited,
whose table had since been renamed.
A whole-file scan allowing one `\n` plus the next line's comment-continuation marker found both
in a single pass over all 515 tracked files, and found nothing else.

**How to apply:** before believing a text census, ask what its reader's UNIT is. Where that unit
is the line and the subject is a phrase, add a whole-file scan beside the census — allow the wrap
plus an optional `*`, `#`, `//`, `--` or `>` continuation — and give it its OWN verdict rather
than folding it into the census totals, whose per-file numbers were measured with the other rule
and would all move for a reason no reader could see.
Its rule can be absolute where the census's is a table: a use the census cannot count cannot be
approved by a count taken with that census, so refuse every wrap outside the exclusions and let a
record that needs one unwrap it onto a line the table can see.
Control it both ways in the same change — a synthetic wrapped sample MUST match, a single-line
occurrence must NOT (or every census hit is reported twice), and a blank line between the halves
must not either — and prove it ARMED against copies of the offending files at the previous commit,
held outside the repository, rather than mutating the tree.
This is [[a-phrase-scan-cannot-see-a-concatenated-sentence]] with the split on the other side: there
the SOURCE splits a string the guard looks for, here the SUBJECT's own wrap hides it from a reader
that cannot cross lines. Both are instances of [[a-guard-must-be-satisfiable-not-just-failable]]:
a census whose zero cannot be distinguished from a broken pattern has not measured anything.
