---
name: a-plugin-set-is-counted-from-its-registry-not-its-filenames
description: "A set whose authority is a REGISTRY the consumer loads has a different size from the files whose names look like members and from the spec clause naming the first version's set; count it from the registry, and expect a reviewer to quote the spec's number as if it were the code's"
metadata:
  node_type: memory
  scope: global
  type: feedback
  originSessionId: f1dc1163-62d8-4afb-b007-83a090901335
  modified: 2026-11-29T00:00:00.000Z
---

A pluggable set — UI components, handlers, adapters, migrations, lint rules — usually has THREE different sizes on one tree, and only one of them is the artifact.

Measured 2026-11-29 in the your-extension-project repository, for one set named "UI Component":

- **4** — files I had matched by name pattern against the component names I happened to know (`filter-bar`, `hover-card`, `label-row`, `split-tab`), carried forward in a handoff's "facts measured this session" block.
- **6** — `docs/specification.md:303` (R-028), naming the set the FIRST VERSION was designed around. A Codex fact-check lens quoted this number and filed the deck's "four" as a defect, recommending the deck say six.
- **11** — `extension/src/blocks/registry.ts`, the object the consumer actually loads, whose own first line reads "every implemented UI Component, keyed by kind; a missing one fails to compile". Five of the eleven were added for one later Template and match no name in either smaller list.

The pattern count is low because a pattern only finds members you can already name; the spec count is low because a spec describes a version, not a tree; the registry is the only one that is a measurement, because it is the thing that is loaded.

So:

- Find the registry BEFORE counting. A file whose comment says "a missing one fails to compile" is the census, and it exists precisely so the set has one place.
- A reviewer citing a spec line for a set's size has named a FACT about the document, never about the code — the same shape as any code-vs-document mismatch. Accept the fact, re-measure the code, and say which number the sentence means.
- When a sentence must carry a number, say where it was counted in the same breath ("eleven in the registry that lists every one"), and name the subset separately where the subset is what the reader needs.
- An inherited measured count about a moving tree is a reading taken at some commit nobody wrote down. Re-run it. Related: [[an-inherited-environment-fact-is-a-stale-measurement]], [[verify-claims-against-artifacts]], [[counting-a-set-is-not-classifying-it]].
