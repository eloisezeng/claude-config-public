---
name: prove-a-served-copy-by-containment-not-a-sampled-checklist
description: Verify a published or served copy by asserting the WHOLE source appears verbatim inside it, never by a hand-picked string checklist — and never draw an absence control from wording the file RETIRED, because the comment recording the removal keeps the phrase and the control then accuses the file for its own changelog
scope: global
metadata:
  type: feedback
---

A publish, upload or deploy hands back a success message, and the question that matters is whether the copy being SERVED carries the source.
The inherited method for that is usually a sampled checklist: pick a couple of dozen distinctive strings and require each to match.
**A checklist samples; containment decides.** One comparison — does the whole source file appear verbatim as a contiguous run inside the served copy? — is strictly stronger than any sample of it, costs one read instead of two dozen judgements about which strings are distinctive, and NAMES the only real difference as a measured byte count.

**Measured 2026-11-28, your-extension-project, republishing `design/mockups/your-project.html` after the published artifact was deleted.**
The handoff prescribed round 7's method, the checklist, and said to derive a fresh list because the page had changed.
I read the served `index.html` back (153,176 bytes) and the branch file (152,630 bytes, 1,959 lines).
The branch file was inside the served copy **verbatim**, one contiguous run; the whole difference was the 546-byte skeleton the publisher wraps around a page — a doctype, a head with charset and viewport, a small `:root` style, and the closing `</body></html>`.
The 26-string checklist then matched 26 of 26, which containment had already guaranteed.

The expensive half was the absence controls.
I drew six from wording the page had RETIRED over its rounds, expecting all six absent.
**Three were present in both copies**, every one of them inside a code COMMENT recording why the thing was removed: `"Start from scratch" is gone, because…` at line 1855, `the entry used to read "Everyone on YouTube", which names a smaller set…` at line 1755, `so there is no "Jump here"` at line 1518.
A careful file documents its own removals, so a retired phrase survives in the sentence that retired it.
The controls were wrong, not the page — but a control that fires has to be adjudicated before anything else, and three of six is a report that reads like a defect.

**How to apply**
- Assert containment first: `served.includes(source)`, then print both byte counts and the wrapper the difference accounts for. Only reach for a checklist where containment CANNOT hold, because the pipeline rewrites the content (minification, entity re-encoding, a templater) — and then say so, since that is a different claim.
- Keep a checklist as the SECOND, independent reading, not the only one: it catches a containment test that read the wrong file. Give it a probe control either way — a real string must read present and a nonsense string absent — `[[absence-needs-a-probe-that-could-see-presence]]`.
- Draw an absence control from what the artifact never contained, never from wording it retired. A retired phrase is exactly what the comment explaining its retirement holds, so the control is about the source's prose, not its behaviour. Where you want to assert retired COPY is gone, scope the search to RENDERED text — strip comments, or press the control in a browser — `[[a-mention-is-not-a-property]]`.
- A control that fires is adjudicated and reported with its lines, never quietly dropped; say plainly whether the control or the subject was wrong — `[[a-control-must-match-the-probes-shape]]`.
- Read a published copy back through the tool's own file read (`Artifact` `action: "read"` with `path`, saved to a scratch dir) rather than into context: the comparison is a script's job, not a reading's — `[[reduce-token-burn]]`.
