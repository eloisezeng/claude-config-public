---
name: a-world-local-repointing-helper-names-every-foreign-fixture
description: A test world that wraps shared fixtures in a re-pointing helper is telling you those fixtures name another subject, so any NEW route delivering one into that world needs the same wrap
metadata:
  type: feedback
scope: global
---

A world-local helper that re-points a shared fixture at the world's own subject — `here(DOC)`
setting `doc.site` to this world's site, a `runsHere(T)` rewriting a template's allowed hosts — is
not a convenience. It is the standing proof that the shared fixture names a DIFFERENT subject, and
its call sites are the complete census of the routes that document travels today.

So when you add a NEW route that delivers one of those documents into that world — a server
answering it over the wire instead of a seed written into storage — the wrap is a requirement your
new route inherits and that nothing enumerates for you. The seeded path had it; the wire path looks
complete without it, because the wire fixture is a whole valid document. It is simply a document
about somebody else.

**Why:** the symptom accuses the consumer, not the fixture. The subject under test applies nothing
and the assertion fails on the RENDERED result, so the next reader debugs the applier, the
injection or the decision table — every part that did its job correctly on an input for another
subject. Nothing type-checks this: both constants are the same type, and both documents are valid.

**How to apply:** before routing a shared fixture into a world by a new path, resolve BOTH subject
constants and print them side by side (`node -e` importing both modules beats reading either file,
since each is derived). Where they differ, give the new route the same object-form override the
world's existing helper performs, overriding only the identity field so every sibling field still
comes from the shared row the real validator is run over. Read a "the subject drew nothing" failure
as a claim about the FIXTURE first, and keep the partial success: a page carrying the chrome but no
artefact says the injection and the record worked and the fault is downstream of them.

Measured: an end-to-end preview row timed out with only the pill host on the page. The shared
`SITE_MAP` fixture described `not-a-real-restaurant.invalid` while the world served `example.com`;
the spec's own seeded path had always wrapped it in `here()`, and the new wire path had not.

Related: [[a-fixtures-identity-can-collide-with-a-product-sentinel]] ·
[[a-test-fixture-may-not-invent-a-payloads-field-names]] ·
[[a-fixture-helpers-default-pins-the-swept-axis]]
