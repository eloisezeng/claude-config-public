---
name: an-ordered-document-correction-may-name-the-wrong-subject
description: A handoff that orders you to correct a document sentence may have measured a DIFFERENT subject filling the same role, so re-measure the subject the SENTENCE names before writing the correction, or you sign a false statement into the spec.
metadata:
  type: feedback
  scope: global
---

A predecessor's ordered correction carries two separable claims: a MEASUREMENT, and the SUBJECT that
measurement is about. The measurement is usually right, and it is the subject that slips — a project
has several things filling one role ("the shipped song" and "the acceptance song", the default
tenant and the demo tenant, the reference dataset and the golden one), and a brief naming the role
instead of the thing reads as settled either way.

So re-measure the subject the DOCUMENT's sentence names, not the one the brief measured. Open the
sentence, name its subject explicitly, and find that subject's own artifact. A document sentence is
the one place where getting this wrong is signed rather than discovered: a wrong fix to code reddens
a test, while a wrong correction to a spec becomes the next six rounds' ground truth. Expect the
original sentence to be TRUE and the correction to be the defect, and look for a sibling line in the
same document stating the same fact independently — that agreement is the cheapest confirmation
there is.

Measured 2026-11-20: a round-2 brief ordered "the shipped song parses as THREE phrases, not one"
against a spec clause about Young And Beautiful. The bundled default lesson is Bruno Mars – Finesse
(three phrases, `[{2,29,2},{31,407,31},{409,428,408}]`); Young And Beautiful is the ACCEPTANCE song,
and its committed fixture carries exactly ONE phrase, `[{anchorBeat: 2, endBeat: 156, firstBarBeat:
0}]`. The spec clause was correct as written, a second spec line said the same thing, and writing
the ordered correction would have put a false sentence into the document. The correction was refused
and the brief's own premise was fixed in the same change, so the next session cannot inherit it.

Related: [[an-inherited-environment-fact-is-a-stale-measurement]] (the measurement goes stale),
[[verify-claims-against-artifacts]], [[codex-parallel-lenses-beat-serial-rounds]] (a code-vs-document
mismatch names a fact and never which side is wrong).
