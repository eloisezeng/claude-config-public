---
name: an-absence-assertion-names-a-spelling-the-feature-has-not-chosen
description: A test pinning a feature's absence guesses the key name the feature will use, so it passes once the feature arrives under a different word; an incidental count beside it is what actually reddens.
metadata:
  type: feedback
scope: global
---

A test written to pin a not-yet-built feature's ABSENCE has to name the thing that would carry it, and it names a spelling nobody has chosen yet.
When the feature lands under a different word the assertion is still true, so it stays green and the deliberate tripwire — often written in as many words, "the task that adds it has to come past this line" — catches nothing.

Measured 2026-11-30 in `your-extension-project`: `extension/test/unit/objects.test.ts` pinned R-023's platform Site Map as absent with three assertions, two of them `hasOwn(properties, "platform") === false` and "no accepted document has a `platform` key".
The feature shipped as a `subject` object whose `what` enum holds `"platform"`, so both assertions remained TRUE with the feature fully built.
The only thing that reddened was an incidental `SITE_MAPS.length === 7` beside them, which moved to 9 because the change added two corpus documents.
An implementation that added the field without adding a document would have passed the whole file.

**Why:** an absence is a claim about a NAME, and the name is the one decision the future author has not taken yet. A presence assertion is a claim about a BEHAVIOUR, which survives any spelling.

**How to apply:** when you land a feature a test pinned as absent, do not relax that test and do not keep the assertions that still pass — ask of each one whether it can still FAIL now, and replace every one that cannot with the assertion it could not make before (here: the enum holds both values, the required list, the shape bound that makes the forbidden state unrepresentable, and a count of accepted documents on EACH side).
Correct the test's own header comment in the same change, because it states the absence as a measurement.
When WRITING such a pin, assert it over the thing that cannot be respelled — the documents, the behaviour, a count on each side of the distinction — never over a guessed key name.
See [[a-positive-control-goes-vacuous-when-the-subject-adopts-its-state]], [[a-missing-field-finding-may-name-a-field-that-exists-under-another-word]] and [[a-guard-must-be-satisfiable-not-just-failable]].
