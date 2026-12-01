---
name: a-done-check-grepping-the-symptoms-file-refuses-the-right-fix
description: A done-check that greps the file where the SYMPTOM was for a token naming the MECHANISM exits non-zero on completed work whenever the fix's right home is a different file — repair the gate by making the symptom's file state the property, never by overriding it
metadata:
  type: feedback
  scope: global
---

A `done-check:` is written from the SYMPTOM, because that is all its author has: the line, the file, the review finding. So it greps that file for a token naming the mechanism — `grep -qiE "timingSafeEqual|constant[- ]time" <the file the finding cited>`. The best fix routinely puts that mechanism somewhere else, because the codebase already says where the rule belongs, and then the gate refuses work that is finished and merged.

Measured 2026-12-01 on your-extension-project. A security review flagged `server/src/http.ts` comparing a request path against the connector's secret address with `===`. The file's own docblock said the address "comes from `connectorPath(secret)`, which is the ONE place the address is spelled", so the comparison's right home was `connector-address.ts` beside it, and `http.ts` kept only the call. The work merged as PR #202 and the declared check then answered **0** on `origin/main` — `git show origin/main:server/src/http.ts | grep -ciE "timingSafeEqual|constant[- ]time"` — because the mechanism it names was correctly one file away. A refusal byte-identical to the work never happening.

**The repair is to make the symptom's file TRUE of the property, not to override the check.** The route gained three lines saying the comparison is constant-time and how, which satisfied the grep (2 matches) and is independently the better artifact: a reader of the route previously learned that the comparison had moved without learning what it now guarantees. An `--no-done-check` override would have left both the gate and the documentation wrong.

**Say plainly that the repaired gate is weak.** A grep for a token is satisfied by a comment, so after the repair the check cannot distinguish the fix from a sentence about it. Name, in the commit and in the handoff, the artifact that DOES carry the property — here a syntax-tree guard refusing any `===`/`!==`/`==`/`!=` in that file that reads `connector.path`. A gate nobody has told the truth about gets trusted for more than it checks.

**Write the next one over the PROPERTY, not the site.** A check phrased "some file under `server/src` other than the symbol's own definition file names it" survives the refactor, because it asks whether a caller exists rather than where the caller is. Prove it refuses the present state before handing it forward: run both halves and read the counts, since a check that cannot fail today is an absent gate rather than a cheap one.

Related: [[a-declared-gate-command-may-never-have-been-run]] · [[a-done-check-runs-in-the-dispatch-directory]] · [[a-mention-is-not-a-property]] · [[a-done-check-may-not-grep-a-symbol-that-does-not-exist-yet]]
