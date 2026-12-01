---
name: a-per-document-validator-leaves-every-cross-document-claim-open
description: Where two documents are each validated alone, any value whose meaning both of them state is unchecked between them, and the helper that would check it usually has no production caller
metadata:
  type: feedback
scope: global
---

A value whose MEANING two separate documents both state is unchecked between them whenever each document is validated alone.
The validator answers "this document is well formed", never "these two agree", so each side can be perfect while the pair is nonsense — and every consumer that reads the value from only ONE of them accepts the disagreement silently.

Find the cross-document helper before assuming the check happens somewhere: it usually EXISTS, and usually has NO production caller, which is the whole defect.
Grep for its callers rather than for its definition, because a helper with a refusal code for exactly your case reads as coverage until you count who runs it.
Then make the consumer read the value from BOTH documents and refuse the disagreement itself, locally — widening the shared validator reaches every other consumer and is somebody else's territory.

Build the reachability proof from the REAL validator, never a reviewer's paraphrase of it: a finding naming a function that does not exist (`parseDocument` for `validate`) still names a true fact, and re-measuring is what separates the two.

**Why:** a reviewer, a typecheck and a test suite all read one document at a time, so nothing in the ordinary toolchain can see this class.

**How to apply:** for each value a change decides on, name every document that states something about it; if more than one does, run each through the real validator alone, run the pair helper, and count that helper's production callers before writing anything.

Measured: a Site Map locating a part named `video-title` while calling it kind `description`, beside a Template calling it kind `name`, returned zero refusals from `validate` on each side; `checkTogether` answered `pair.part_kind` for the pair and had no caller anywhere in production, so the Genius search was built from a description element's text — review round 2's defect at a smaller radius.

Related: [[a-validated-write-surface-has-an-unvalidated-sibling]] · [[a-registry-union-is-not-a-union-of-the-document-that-offers-it]] · [[a-gate-may-not-read-its-verdict-from-the-gated-party]]
