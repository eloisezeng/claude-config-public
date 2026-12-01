---
name: a-writers-optional-extras-parameter-splits-it-from-its-own-check
description: A generator function whose output a "would the writer accept this?" check recomputes by calling it with no arguments cannot take its real content through an optional parameter only the writer fills.
metadata:
  type: feedback
scope: global
---

A repository that answers "would the writer accept what is on disk?" by CALLING the writer — one
program, one verdict, rather than a second copy of the rule — makes every optional parameter of
that writer a fork in the rule. The check calls `write(site)`; the generator's `main()` calls
`write(site, theRealExtras)`. Both are honest, and they compute different files, so the check fails
for ever on a correct tree, and the repair somebody reaches for is widening the check.

Measured 2026-11-30 in `your-university_scheduler`: `llmsTxt(site, extraSections = [])` had no caller
passing extras until a change needed three per-term sections in `public/llms.txt`.
`agents/check_seo_surface.mjs` calls `llmsTxt(site)` with no arguments and compares the result
against the on-disk file. Feeding the sections from `main()` alone would have reddened that check
permanently — the trap the generator's own header already recorded about two implementations of one
rule.

**The fix is the DEFAULT, not the call site.** Make the parameter default to the real value
(`extraSections === null ? deriveThem(site, root) : extraSections`), and keep the parameter only so
a test can hand in its own. Then the writer and the check are one program again, and a caller that
passes nothing gets what is published. Use a `null` sentinel rather than `[]` or `undefined` when
"the caller deliberately wants none" must stay expressible.

The tell, before you write anything: grep the writer's callers and count how many pass each
optional argument. A parameter no caller fills is not a seam — it is a place the rule is about to
split. **[[a-guard-that-predicts-a-writer-must-be-that-writer-run-dry]]** is the same fact from the
guard's side; this is what it demands of the writer's signature.

A sibling of the same shape, measured in the same change: a guard whose population is "tracked,
hand-written source files" classifies them by PATH and by a generated-by banner, so a GENERATED
BLOCK inside a hand-written file is invisible to it and the file is judged on the generator's
output. Check a text guard's population rule before putting generated content into a hand-written
file — see [[a-text-guards-population-must-come-from-version-control]].
