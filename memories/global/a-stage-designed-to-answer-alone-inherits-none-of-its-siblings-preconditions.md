---
name: a-stage-designed-to-answer-alone-inherits-none-of-its-siblings-preconditions
description: "A branch a design privileges to 'answer alone, with nothing else consulted' also skips every PRECONDITION its siblings establish (a wait, a read, a refresh), so it is the first thing to touch the artifact and measures it unprepared — and a downstream detector then converts 'not ready yet' into a verdict about the subject; the tell is that the PRIVILEGED path gets the worst outcome while the ordinary path succeeds, and the wait belongs where the evidence is READ, never in the branch the design forbids to consult anything"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A decided design that one branch "answers alone" is about what it may CONSULT, and it silently also decides what it may not WAIT for.

The instance.
A browser extension's fit ladder had three rungs.
Rung 1 broke out of the loop the moment a remembered pick was found, deliberately, pinned by its own unit test.
Rung 3 called `matchCounts(..., wait: SPEC_CONTENT_WAIT)` and so waited ten seconds for the page's content before answering.
The apply that ran after rung 1 therefore reached a script-rendered page as the FIRST thing to touch the document: it read `partsInMap: 5, partsStillMatching: 0` while nine items appeared moments later, and `detectSiteChange` read those pre-render counts as proof the site had changed its markup.
The person who asked the product to remember a site got the worst behaviour on every script-rendered site; the person who pressed the ordinary button on the same page waited and succeeded.
That asymmetry — privileged path worse than the ordinary one — is the tell, and it names the missing precondition without any instrumentation.

Where the wait goes.
Not into the privileged branch: adding a consultation there contradicts the decided design and re-opens its own adjudication.
It goes where the EVIDENCE IS READ, immediately before the downstream decision, because that is the one site that can tell the two meanings apart.
Key the wait on the shared "is the artifact ready?" predicate, never on the selectors the downstream decision is itself about: keyed on the latter the wait asks the detector's own question, and a subject that really did change pays the whole limit before any repair.
Then re-take the measurement after the wait and hand the detector THAT reading, and give the "never became ready" case its own verdict from the existing vocabulary, because an artifact with no content is not a CHANGED artifact and accusing it of changing is a second defect on the same line.

Write the adjudication down before the fix, and fix it with a row that fails against today's code: the fixture is a bridge whose counts are zero on the first call and real on the second.
See [[a-new-first-guard-retires-the-old-ones-coverage]] for the sibling shape, a path that bypasses what another path establishes.
