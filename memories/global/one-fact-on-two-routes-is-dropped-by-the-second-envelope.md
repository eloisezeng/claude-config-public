---
name: one-fact-on-two-routes-is-dropped-by-the-second-envelope
description: A value added to one response path is silently absent from its sibling path, because each assembles its own envelope and each has its own green tests
metadata:
  type: feedback
scope: global
---

When you add a FIELD to a response, ask which other route carries the same fact — a sync error body
and an async job-status payload, a REST response and a webhook, a page's props and its API handler.
Each one assembles its OWN envelope around the shared value, so adding the key to one leaves the
other reading the way it always did. Nothing fails: the new route's tests assert the new key and
pass, the old route's tests assert the old keys and pass, and the feature is dead for every client
that happens to use the sibling.

The costly shape is that the producer of the fact is shared while the SERIALISER is not, so a search
for the fact's own name finds the one place that computes it and reads as complete. Enumerate the
SERIALISERS instead, and close the gap with the same required-parameter census the first route used:
make the field keyword-only and REQUIRED on whatever hands the fact to each envelope, so every
call site has to state it and `None` is an answer rather than an omission. Then assert the two
bodies EQUAL for one input in one test, so the single downstream parser cannot be reading two shapes.

**A second required keyword RETIRES the test that the first one is required**, because with both
omitted the error is satisfied by either: supply the new one in the old row, match on the parameter
NAME, and give the new requirement its own row matching on its own name.

Measured 2026-11-23 (your-project, Track B T6): the sync 422 sent `captureBoundary` from the commit that
introduced it; the async job payload had no field for it at all, so the browser's whole
picker-routing decision was dead for every async capture refusal while every assertion about the 422
body read green. Found by asking who else serialises the refusal, not by any test.

See [[a-vendor-behaviour-your-design-relies-on-may-be-opt-in]],
[[a-new-first-guard-retires-the-old-ones-coverage]].
