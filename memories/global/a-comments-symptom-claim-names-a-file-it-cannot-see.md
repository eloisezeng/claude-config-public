---
name: a-comments-symptom-claim-names-a-file-it-cannot-see
description: "A comment that names the user-visible symptom of its own limit is making a claim about a DIFFERENT file, which nothing typechecks — trace the named surface to the value it actually reads before building on it"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

When a comment says "getting this wrong shows up as *X* on screen", it has left its own file. Its claim about the rule is checked by the tests beside it; its claim about *X* is checked by nothing at all, and it is usually the half a reader starts from.

**Measured 2026-11-16.** `seekSettled.ts` carried, through several review rounds, "a wrong ACCEPT shows the abandoned count highlighted for the frames until the real landing arrives" — a limit of a seek-arrival rule, named by its symptom on the count strip. The rule reaches the UI through exactly one channel, `headTime()`, which is `getSeekTarget() ?? getCurrentTime()`. The count strip's active-count poll reads `handle.getCurrentTime()` directly and never calls `headTime()`, so the rule's verdict cannot reach the highlight at all. Ten two-click gestures in a real browser flashed the abandoned count ten times out of ten — i.e. the flash is what the gesture does, not what a mis-guess does. What a wrong accept really costs is a wrong RESUME: `headTime()`'s readers are the transport.

**Why:** the comment's claim about the rule and its claim about the screen have completely different review exposure. The first is a sentence next to the code it describes, read by everyone who touches it. The second is a sentence about a file the reader does not have open, and it survives because disproving it means tracing a value across a module boundary that no compiler, test or lens is pointed at. A wrong one is expensive out of proportion to its size: it sends the next reader to the wrong file, and it mis-prices the limit, because "a brief flicker" and "the lesson resumes in the wrong place" are not the same bug.

**How to apply:** treat a symptom sentence as a cross-file claim with a named subject. Trace the surface it names to the value that surface actually reads, and confirm that value is downstream of the rule — one grep for the accessor usually settles it. Reproduce the symptom before you accept the attribution, and read a reproduction rate near 100% as evidence that something *other* than the rare mis-guess is producing it. When the attribution is wrong, correct it in the same change and say where the cost really lands, naming the file and line of the real reader; leaving the rule's own description correct while its symptom points elsewhere is the shape that persists. Related: [[verify-claims-against-artifacts]], [[absence-needs-a-probe-that-could-see-presence]].
