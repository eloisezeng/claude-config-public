---
name: a-ui-state-no-fixture-can-reach-ships-as-a-pure-decision
description: a spec's test demand can name a rendered state no affordable fixture reaches, because the state's two preconditions exclude each other everywhere except one exotic path — ship the DISPOSITION as a pure function over all states and assert the renderer READS it for every state the fixture can build, which is the half that keeps it from becoming a second policy
metadata:
  type: feedback
scope: global
---

A plan's test demand can name a **rendered state that no fixture you can afford to build will reach**, and discovering that is a fact about the product rather than about the test. The shape: the state needs two flags at once, and everything in the design keeps them apart. The one path that produces both is an exemption added later — a record that owns a term *except* when the user imported it, a row that is history *except* on the tab it was imported into — and reaching it costs a fixture of a different order (measured: a transcript PDF rendered against a **legacy build** of the site, which is what the one existing test of that state already pays for).

**Why:** the two wrong answers are both expensive. Skipping the claim leaves the precedence unasserted, and precedence is exactly where a later edit reverses an order nobody wrote down. Building the exotic fixture buys one assertion for a day's work and couples your test to machinery it is not about.

**How to apply:**

- **Ship the disposition as a pure function over ALL its states**, including the unreachable one: `titleFor({ flagA, flagB, flagC, ...named fields })`, every field REQUIRED and never defaulted, and assert the whole state table — a defaulted flag answers a question nobody asked. Three booleans is eight rows, and writing all eight costs nothing.
- **Then assert the renderer READS it.** For every state the fixture CAN build, read the rendered attribute AND what the function answers for that element's own flags in the same breath, and assert they are EQUAL. Without this half the pure function is a second policy that agrees with the renderer by coincidence, which is the defect in `[[a-pure-decision-with-no-caller-passes-every-test]]` wearing a tidier costume.
- **Say in the function's own comment why it is a function** and not three template holes, naming the state that cannot be rendered and the test file that already pays for it. The next reader's first instinct is to inline it back.
- **Name the existing end-to-end test that still covers the reachable half** and check it is green and not in your known-red set, because it is now your regression guard for the branch your fixture cannot visit.
- **Mutate the precedence and the ORDER, not only the outcome.** Those mutants are invisible to every rendered surface — every production caller already passes what the guard demands — so they are killed only by the assertions on the pure function's own intent, which is the same class as `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`.

This is the structural answer to `[[eval-clauses-are-code-not-prose]]` when the rule's trigger is not "the rule is written in prose" but "the rule's deciding state is unreachable from here".
