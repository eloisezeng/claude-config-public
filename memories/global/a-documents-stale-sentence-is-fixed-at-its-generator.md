---
name: a-documents-stale-sentence-is-fixed-at-its-generator
description: "A document whose own header names the tool that counts its numbers cannot be corrected by hand — the next regeneration restores the stale sentence; teach the GENERATOR, pass the new measurement in as its own argument, and prove the change by a DIFF that moves only the intended lines"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A results document usually says, in its own first lines, who wrote it: "every number below is counted from that run's results file by `<tool>.mjs`". Once it says that, a hand edit to any sentence in it is a change with a known expiry date — the next run of that tool restores the old wording, and the stale claim comes back with the document's full authority behind it.

**Why:** the hand edit and the generator are two writers of one artifact, and the generator is the one that runs again. A sentence saying "this is not measured here" is exactly the sentence a measurement is supposed to retire, so it is exactly the sentence that comes back.

**How to apply:** before correcting a document, read its header for a generator; `grep -rn '<document name>' --include='*.mjs' --include='*.sh'` settles it when the header does not. Then fix the generator, not the document: pass the new measurement in as its own argument (an optional second results file, say) so the tool counts the new numbers from the new artifact under the same rules as the old ones, and make the stale sentence a BRANCH — present when the new argument is absent, replaced by the measured fact when it is given. Regenerate and read the DIFF: it must move only the lines the change is about, which is also the proof that the document's other numbers are reproduced byte-for-byte from the same inputs. Where the new numbers can be derived two ways, compute them by hand first and require the generator's output to agree.

Measured 2026-11-30 in `your-extension-project`: `examples/exercise/tools/voice-open-models-results.md` said the browser route's "speed is not measured here and will be slower than Metal", and that sentence came from line 50 of `voice-open-models-report.mjs`. Teaching the report tool to take the browser run's results file as a third argument turned it into a measured paragraph plus a row in the speed table; the regeneration's diff was four lines, every other number unchanged, and the generated figures matched the hand computation exactly.

See also [[a-generator-writing-a-fixed-tracked-path-clobbers-the-last-run]] and [[verify-claims-against-artifacts]].
