---
name: a-progress-filter-matches-the-subjects-own-vocabulary
description: A watch filter built from verdict words matches the TEST TITLES of the suite it watches, because the product and the verdict use the same words — anchor the filter to line STRUCTURE, never to a domain substring
scope: global
metadata:
  type: feedback
---

A monitor filter assembled from the words a failure would print (`refus`, `error`, `fail`, `skip`,
`timeout`, `expired`) matches the NAMES of the tests it is watching, not only their outcomes.
The suite under test describes the product, and a product's error handling is described in exactly
the vocabulary a verdict uses — so the collision is the normal case, not bad luck, and it is
sharpest in precisely the repository where the feature under review IS refusals, failures or
timeouts.

**Why:** every matching line becomes a notification, so a passing test arrives looking like a
problem and the watcher's context fills with good news it did not ask for. The failure mode is
quiet in the other direction too: once the stream is noisy, the one line that matters is one
notification among many.

**How to apply:** anchor a progress filter to line STRUCTURE rather than to a substring of the
domain — a leading `^PASS`/`^FAIL`, a summary line's own prefix, the runner's totals line, the
merge script's `^merged:`. Where the runner marks outcomes in a column (`✓`/`×`/`-`), match the
MARK, not the title beside it. Before arming, read a sample of the log the filter will meet and ask
which lines it hits that are not outcomes; a filter whose hits include a test NAME is the defect.
Keep the coverage rule from [[report-background-progress-with-eta]]: widen to every TERMINAL state,
and widen by adding structural anchors rather than more domain words. When the filter floods
anyway, stop the monitor and fall back to a single-notification waiter — a background `until`
loop on the process, which fires once — rather than tightening the grep in place while the
notifications keep arriving.

Measured 2026-11-16 while watching a merge script's full check run: the filter carried `refus` to
catch a merge refusal, and three PASSING end-to-end tests matched it on their TITLES alone, because
each of those tests asserts that the product refuses something. Each arrived as its own
notification while the session sat 5K tokens short of auto-compaction, and the branch under review
was itself about a refusal — which is why the collision was certain rather than unlucky.
