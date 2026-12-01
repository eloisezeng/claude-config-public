---
name: a-hiding-mutant-is-a-no-op-under-an-author-display-rule
description: A presence assertion over querySelectorAll counts an element nobody can see, and the obvious mutant for it — the `hidden` attribute — is a no-op wherever author CSS sets `display`, so it reads SURVIVED and accuses the assertion
scope: global
metadata:
  type: feedback
---

An assertion that reads a list of elements and compares their names is a claim about the **DOM**, not about what a person sees.
An element still in the tree with `hidden` or `display:none` on it is counted by `querySelectorAll` and shows nobody anything, so the assertion passes on the exact regression it was written to catch: the one deleted from the rendered page.

Measure a **rendered height** beside each name rather than the name alone.
Mine compared the four names a container renders and passed; the assertion only became real once each element carried `getBoundingClientRect().height > 20` with it.

**The mutant that exposes this is itself the trap.**
Hiding one of them with the `hidden` attribute changed nothing, because the stylesheet gives that class an author `display:flex`, and an author declaration outranks the user agent's `[hidden]{display:none}` rule.
The battery therefore printed SURVIVED, which reads as a verdict about the assertion when it is a verdict about the mutant: nothing was ever hidden, so there was nothing to observe.
`hidden` only hides an element the stylesheet says nothing about.

Arm a hiding mutant with an **inline** `style="display:none"`, which no author rule can outrank, and confirm the subject does not rely on the `hidden` attribute before concluding anything about it — all five matches for "hidden" in mine were `overflow:hidden`.
A SURVIVED verdict whose mutant you cannot prove changed the rendered output is one measurement short, exactly like a mutant you cannot prove armed.

