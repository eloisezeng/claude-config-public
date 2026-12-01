---
name: moving-a-decision-earlier-inherits-every-input-it-has-gained
description: A task that moves a decision earlier in a pipeline must be re-checked against every input that decision has GAINED since the task was written, by RUNNING it with the arguments the moved call site would pass.
metadata:
  type: feedback
scope: global
---

A plan task phrased as "this decision moves earlier" (a disposition computed before the write instead of after it, a validation hoisted to the boundary, a check folded into a transaction) was written against the decision's signature AS IT WAS THEN.
Later tasks in the same arc routinely give that decision a NEW REQUIRED INPUT, and the tasks that SUPPLY the new input sit even later in the order — so the moved call site has nothing to pass, and the honest-looking placeholder is the defect.

**Why:** the mismatch is invisible to every cheap check. The typecheck cannot see it in a dynamically typed tree; the tests cannot, because the task is not written yet; and a document review of the task in isolation cannot, because each task is individually consistent — the ORDER is the only artifact that is wrong. Measured on one arc: a task moving the sign-in disposition ahead of its authorizing write was ordered before the two tasks that parse and thread the presented nonce, so the moved call would have passed `null`; run against the real rule, an otherwise-valid row answered `wrong-browser` for a presented `null` and `valid` only for the matching hash — a total sign-in outage wearing a security refusal's costume, and it would have shipped as one commit's "red first".
A placeholder taken from the subject's own row instead of `null` is worse, not better: it makes the gate read its verdict from the party it gates — `[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`.

**How to apply:** before writing such a task, RUN the decision with exactly the arguments the moved call site would pass, print the answer, and compare it with the answer the unmoved site gives today; a divergence is an ORDER finding, not an implementation detail. Fix it by moving the ORDER (the suppliers first), never by inventing a placeholder, and prefer the arc's own precedent for reordering over merging tasks — though merging is right when the moved site literally cannot be written without the supplier. Ask in the same pass whether the move also DUPLICATES the decision's call site: a decision hoisted ahead of a write usually still needs a second call after it to explain what the write declined, and a spec that says "there is exactly one caller" is then stale — `[[a-plans-test-and-its-implementation-are-two-claims]]` · `[[review-each-fix-against-base-not-the-previous-head]]`.
