---
name: use-claude-artifact-not-lavish
description: "the user retired lavish-axi on 2026-11-28; every visualization, mockup, review surface and design Q&A page is published as a Claude Artifact"
metadata:
  node_type: memory
  type: feedback
  scope: global
  originSessionId: bf6a0242-6843-41b0-9751-7d2ac4a1ef6e
  modified: 2026-11-28T17:10:14.025Z
---

Publish every visualization, mockup, review surface, and design question page as a Claude Artifact (the `Artifact` tool), and never open `lavish-axi`.

The user said on 2026-11-28, in the your-extension-project design interview, right after I opened a Lavish page: "Don't use lavish anymore, always use Claude Artifact."
She gave no reason; the your-project mockup she was reviewing at the time was already a Claude Artifact that she comments on directly.

**Why:** it is her explicit standing instruction, and it supersedes [[visualize-in-browser]], [[brainstorm-in-lavish]], [[lavish-artifact-prefs]], and the old "For human review, use `lavish-axi`" line in CLAUDE.md.

**How to apply:** when she says "visualize", or when a design question needs a picture, write an HTML page and publish it with the `Artifact` tool.
An Artifact cannot send answers back to the session the way a Lavish poll did, so give the page a "Copy my answers" control whose text she pastes into chat, or read her comments on the Artifact with `ArtifactComments`.
Scientific figures still go to matplotlib (my reading: her sentence was about the Lavish review surface, not about figures).
