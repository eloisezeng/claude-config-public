---
name: a-readiness-mark-is-invisible-in-the-state-that-draws-nothing
description: A ready-mark on the element whose only content is the subject is attached but not visible in the empty state, so a default visibility wait times out on exactly the state the test exists to read
scope: global
metadata:
  type: reference
---

A surface that marks itself ready (`data-x-ready` on its rendered root) is waited on with a default `waitFor()`, which waits for VISIBILITY, not presence.
An element whose only content is the subject has ZERO SIZE in the one state that draws none of the subject, so it is attached and hidden, and the wait times out after the full test budget on exactly the state the test was written to read.
The timeout names the ready mark, so it reads as a product that never rendered rather than as the harness measuring the wrong property.

Measured 2026-11-29 in your-extension-project: a first-time-setup renderer's "setup finished" state draws no step, and `page.locator("[data-setup-ready]").waitFor()` spent 30 seconds reporting `64 × locator resolved to hidden <body data-setup-ready="">`.

**How to apply:** wait with `{ state: "attached" }` on any readiness mark, never the default; and keep asserting the empty state as that state's own ANSWER, with the non-empty states as its control in the same spec, since "nothing drawn" is also what a harness that never loaded produces — `[[absence-needs-a-probe-that-could-see-presence]]`.
A sibling surface whose mark looks safe is only safe because it always draws at least one child, which is a property of its data and not of the mark, so it inherits the class the moment an empty state becomes reachable — `[[enumerate-the-transforms-between-authoring-and-use]]`.

Related: a harness needs a SERVED ORIGIN only when the subject must be mounted into a page that has one; a module that needs a document and its own bundle can be bundled to an IIFE and injected through `setContent`, which keeps the spec out of a shared port-offset table several worktrees are editing at once.
