---
name: a-normalizing-step-is-invisible-to-an-already-normal-fixture
description: A mutant replacing a derived value with its source survives every fixture whose source is already in the derived form, so the disagreeing fixture differs only along the normalization axis.
metadata:
  type: feedback
scope: global
---

When code parses an input and stores or forwards its OWN re-serialized value, the mutant that stores the raw input instead is **unobservable** for every fixture whose bytes already equal the normalized form — which is every fixture a person writes by hand, because `JSON.stringify` of a literal is already compact and already in declaration order.

The mutant reads SURVIVED and the natural conclusion is that the assertion is weak. It is not: no assertion over that fixture CAN see the difference.

**The disagreeing fixture differs from the accepted value along the normalization axis and nothing else.** For JSON that is whitespace (`JSON.stringify(blob, null, 2)`, which `JSON.parse` ignores, so the validator still accepts it) or member ORDER (the walker emits schema order, the client sent its own). Assert the stored bytes equal the producer's serialization of the producer's value, read from the producer, and add a second assertion that the client's formatting left no trace.

Measured: `const text = JSON.stringify(parsed.blob)` mutated to `const text = blobText` survived all 70 assertions of a plan-write test; the pretty-printed body killed it on two.

**Why:** a validate-then-store path has two candidate values that agree for almost every input, so the property "what is stored is what was validated" has one narrow witness. Without it the code is one careless edit away from storing bytes nothing checked.

**How to apply:** before arming a pass-through mutant (`derived` replaced by `source`), ask what fixture makes the two differ, and build it along the one axis the transform owns. If no reachable input makes them differ, say so in the file and name where the discrimination moved — `[[a-surviving-mutant-may-mean-the-property-is-unobservable]]` · `[[a-clause-is-unkillable-while-a-sibling-clause-rejects-the-same-input]]` · `[[plan-assertions-need-reachable-alternatives]]`.
