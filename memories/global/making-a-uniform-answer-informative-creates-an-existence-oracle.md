---
name: making-a-uniform-answer-informative-creates-an-existence-oracle
description: A fix that makes one answer depend on a private fact turns a previously uniform answer into an existence oracle, and the visibility gate it now needs is absent precisely because it was never needed before
metadata:
  type: feedback
scope: global
---

An answer that was UNIFORM leaked nothing, so it carried no visibility gate — correctly, because
there was nothing to gate. The moment a fix makes that answer depend on a fact about the subject,
the answer starts reporting whether the subject EXISTS, and the missing gate is not an oversight
in the fix: its absence was sound until the fix landed.

This is why the class survives review. The diff adds a read of a table the module already reads,
the sibling handlers look the same at a glance, every test passes, and nothing in the change
resembles a permission bug. Measured 2026-11-30: deriving a stored record's category from the
subject's own document made a report's answer distinguish "this server does not hold it" from
every other case — so the answer told a caller that somebody's PRIVATE record exists, a fact the
read endpoint refuses to give. Reporting had leaked nothing the hour before, because every report
got the same sentence.

So, whenever a change makes an answer vary with a fact about the subject:

- Ask what the answer said BEFORE. If it was uniform, the change is introducing the distinction,
  and the gate question is new rather than pre-existing.
- Find the READ endpoint for the same subject and copy ITS predicate at ITS scope. Do not write a
  second visibility rule; the siblings' docblocks usually state the property in as many words
  ("not readable and not held answer the SAME ...").
- READ THE CLAUSE ORDER THE SIBLINGS USE. A visibility helper often resolves a child row and
  THROWS when there is none, which is exactly the absent subject the new branch is about — so
  gating before the existence read converts a required answer into a fault. Measured: the sibling
  carried a comment saying the order was load-bearing, and taking the obvious order would have
  thrown for the one input the governing decision exists to serve.
- Route the unreadable subject into the SAME arm as the absent one, so absent, private and
  unlisted answer identically.
- Pin it by flipping ONE fact on ONE fixture and asserting BOTH directions: hidden answers
  byte-for-byte what a never-held identifier answers, and raising the level makes the same call
  succeed. Without the second half the first passes for a fixture that never worked. Close the
  oracle in the STORED ROW too, not only in the sentence.
- Census the sibling reads of the same table and classify each, rather than fixing the instance.

Related: [[mirror-a-gate-at-its-exact-scope]], [[fix-the-class-not-the-reported-instance]],
[[an-unreachability-claim-must-name-its-condition]].
