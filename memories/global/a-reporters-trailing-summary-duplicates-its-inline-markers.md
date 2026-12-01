---
name: a-reporters-trailing-summary-duplicates-its-inline-markers
description: node:test prints every failing or cancelled row TWICE — once inline as the file runs and again under a trailing summary — and ONLY the second carries the reason, so a probe reading the first occurrence sees no error text and reports a sound kill as unproven, while a count over both doubles
scope: global
metadata:
  type: reference
---

`node --test`'s default reporter emits each failed or cancelled row twice:

    ✖ a page that announced itself from an address with no site key is told THAT (0.9ms)
    ... counts ...
    ✖ failing tests:

    test at test/unit/x.test.ts:188:1
    ✖ a page that announced itself from an address with no site key is told THAT (0.9ms)
      AssertionError [ERR_ASSERTION]: Expected values to be strictly deep-equal:

The **inline** marker has nothing under it.
The reason — `AssertionError`, or `'test timed out after Nms'` for a cancelled row — appears only in the trailing section.

Two consequences, and both bit the same probe:

- A probe that locates `✖ <row>` with a FORWARD search finds the inline one and reads an empty block, so it reports a kill that happened as not having happened. Measured 2026-11-30: a mutation harness called all four of its mutants `NOT PROVEN` purely from this, while every one of them had in fact been killed by a named `AssertionError`. Search with `rfind`, or scope the search to the text after the summary heading.
- A regex count over the whole output DOUBLES. The same harness printed "failing rows (6)" for three distinct rows. Dedupe preserving order before reporting a count.

Generalise it rather than remembering the one tool: **a reporter with a trailing summary section duplicates its inline markers, and the detail lives in exactly one of the two.** Before asserting on a reporter's output, print one real failing run's bytes and find where the reason actually is — `[[control-a-settle-detector-on-captured-output]]`. This is the class where a probe you wrote ninety seconds ago to confirm what you expected is the thing that is wrong, not the subject (`[[absence-needs-a-probe-that-could-see-presence]]`).
