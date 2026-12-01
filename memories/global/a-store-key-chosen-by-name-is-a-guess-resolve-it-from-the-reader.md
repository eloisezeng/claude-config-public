---
name: a-store-key-chosen-by-name-is-a-guess-resolve-it-from-the-reader
description: Choosing a storage key because its name matches the concept, rather than resolving it from the code that reads it, fails in both directions — an empty probe reads as a product defect and a seeded fixture leaves the rule unmoved
metadata:
  type: feedback
scope: global
---

Never pick a storage key, query parameter or config path because its NAME matches the concept you are after. Resolve it from the code that READS the value, and when you are probing rather than writing, list the whole namespace instead of testing one prefix.

Both halves of this cost me a wrong diagnosis in one window, in opposite directions:

**Reading.** A probe looked for `your-extension-project.tab/<id>` in session storage, found nothing, and I reported that the page record was absent, so the feature's counts were zero and its rule answered "draw nothing". I wrote that into a commit message and opened a lane for the product defect. The record was at `your-extension-project.page/<id>`; `your-extension-project.tab/` holds a tab's preview. **A probe keyed on a guessed name cannot tell "the value is absent" from "I asked for the wrong name", and the two are byte-identical in the output.** Dumping `Object.keys(storage)` answered it in one call and should have been the first call, not the fourth.

**Writing.** The real cause was a fixture I had just added, seeding `your-extension-project.setup-approval` — the key whose name says "setup approval" — when the rule's reader calls `store.setupApproved()`, which reads a boolean at `your-extension-project.approval`. Two keys held one fact and only one had a reader. The seed wrote the other, the rule correctly answered "unapproved", and the symptom pointed at the feature rather than at the fixture.

So: `grep` the reader, read the key off IT, and name the reader in a comment beside the seed. Where the probe is an absence proof, enumerate the namespace and paste the whole key list — a measured list of what IS there is the only evidence that what you wanted is not.

Two keys holding one fact is itself worth filing when you find it: the unread one is a trap for whoever wires up its writer, and the symptom will name the consumer, never the key.

Related: [[absence-needs-a-probe-that-could-see-presence]] demands a control that could see presence; this adds that the NAME is part of the probe and needs the same scrutiny. [[verify-claims-against-artifacts]] · [[a-verification-probe-must-read-the-key-the-writer-wrote]]
