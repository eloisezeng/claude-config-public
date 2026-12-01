---
name: an-inherited-prediction-names-a-population-count-it
description: A handed-forward "expect N of these to still fail, and here is the mechanical remedy" is a claim about a POPULATION — count the members of the mechanism it blames before applying the remedy, because a property of a shared helper cannot explain a failure in a minority of its users
scope: global
metadata:
  type: feedback
---

A predecessor's prediction of which tests will still fail, with the remedy already named, is the most persuasive thing in a handoff and the least checkable: it reads as a measurement and it is a reading.

Measured 2026-11-20. An inherited brief said two of twelve failures would survive a fix, both because `e2e/helpers/localDefaultLesson.ts` deliberately pins a plan so a `isDefaultLesson` predicate does not match it, and that the remedy was "the SAME MECHANICAL CLASS as item 5 — give that helper the missing field". The brief even said the prediction came from reading the helper rather than from a run, which is honest and still not enough.

The run gave **13 failures, not 2**. One grep settled the remedy: **44 spec files import that helper.** Five of the 13 failures import it and **39 importers pass**. A property of a shared helper cannot explain a failure in five of its own forty-four users, so the named remedy would have changed a fixture every passing spec also reads, to fix none of them.

**The check is a count, and it is one command.** Before applying a remedy aimed at a shared mechanism (a helper, a fixture, a base class, a config default), count that mechanism's users and split them by outcome. A remedy is only plausible when the failing set and the user set roughly coincide; a minority failing INSIDE the user set means the cause is elsewhere and the remedy is a change with no measured target.

Then expect **more than one cause**: histogram the failures' own error lines before fixing any one. In the same run the 13 were a 1/2-grid assertion pair, three different locators, a `page.evaluate` on `null`, two test timeouts and a sync assertion — classes that are invisible one failure at a time and appear only as counts.

Related: `[[counting-a-set-is-not-classifying-it]]`, `[[an-inherited-environment-fact-is-a-stale-measurement]]`, `[[a-new-detectors-first-run-measures-the-detector]]`, `[[verify-claims-against-artifacts]]`.
