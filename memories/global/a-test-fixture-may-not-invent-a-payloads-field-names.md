---
name: a-test-fixture-may-not-invent-a-payloads-field-names
description: A fixture standing in for an external payload must be copied from a measured response, or the test and the code agree with each other and with nothing real
metadata:
  type: feedback
scope: global
---

When a fixture stands in for a payload something else produces — an endpoint's JSON, a CLI's output, a webhook, another team's file — copy it from a MEASURED response and say in a comment where and when it was measured.
A fixture whose field names you invented makes the test and the code agree with each other and with nothing real, and the test goes green on code that is wrong for every actual input.

**Why:** measured 2026-10-17. A report renderer read `commit`, `sha`, `builtAt` and `buildTime` from a build-information endpoint; the endpoint answers `git_commit`, `build_time`, `git_branch` and a ready-made `build_label`.
The renderer therefore printed "reported, but with no commit or time field" for every real run, and its whole-output unit test passed, because the fixture used the same invented names.
A typecheck cannot catch this: the payload's type was `Record<string, unknown>`, which is what an unparsed external payload honestly is.
Nothing found it until I read a real run file by hand.

Where the producer is YOUR OWN code there is a validator to settle it with, and the invented shape stays invisible for exactly as long as nothing READS the field.
Measured 2026-11-26: nineteen `GET /plan` fixtures answered `blob: {}`, and the route that stores a plan parses every body through the project's own `parseAccountBlob`, which refuses `{}` with `bad-shape` at `programs_v2` — so no server could ever have held it.
Nothing reddened for six tasks, because the page copied the blob into its state and read nothing out of it; the first feature that read it turned 240 passing assertions into 80 failures that all accused the new code.
So run every fixture that stands in for stored or received data through the WRITER's own parser in the test file itself, as an assertion, and replace an unstorable one with a value measured from the product's own request rather than a tolerance added to the reader.
Beware the replacement that is right by accident: the first "empty plan" I measured was the body a freshly booted browser sends, which carries one auto-detected major and one schedule tab, so every fixture read as settled only because both sides happened to be EQUAL.
A fixture has to say which of EMPTY, EQUAL and DIFFERENT it means, and the control that proves it is a second subject holding a different value.

**How to apply:** take the fixture from the artifact, not from the field names you would have chosen.
Where the real payload already composes the string you were about to assemble — here a ready-made label field, which the producer builds as "<commit> built <time>" — render THAT rather than reassembling a second wording of the same facts, and add only what it leaves out.
Related: [[use-the-products-own-label-never-an-invented-name]], [[verify-claims-against-artifacts]], [[a-new-detectors-first-run-measures-the-detector]].
