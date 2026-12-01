---
name: census-a-signature-change-by-the-symbol
description: "A signature change's call-site census comes from the FUNCTION's name, never from the field the old signature happened to read — the caller that reads no such field is invisible to the field grep and is usually the one that breaks"
metadata:
  type: feedback
scope: global
---

When you change a function's signature, take the call-site census by grepping the FUNCTION's own name across every tree that can call it — the production directory AND the test directory. Never take it from the data the old signature happened to read, however naturally that grep falls out of the work.

The two greps answer different questions and the difference is not symmetric. A grep for the FIELD finds every caller that mentions it; a caller that holds the value in a local, receives it as a parameter, or gets it from an enclosing scope mentions the field nowhere and is absent from that census entirely. Those are the callers the field grep is blind to, and they are usually the ones that break, because they are the ones whose own code did not have to change.

**Why:** measured on a four-parameter-to-three-parameter change in one file — `grep -n sectionIdx` named seven reader sites, all seven were converted, and the new REQUIRED third parameter then threw from an EIGHTH call site in a different function that reads no `sectionIdx` at all, plus two more in `agents/`. Nothing in the field census could have named any of the three. The required parameter is what made the miss loud instead of silent, which is the other half of the rule: in a language with no compiler, a REQUIRED never-defaulted parameter plus a type guard that NAMES the old calling convention is the only census the runtime can give you — `[[encode-the-invariant-in-the-shape-not-another-guard]]`.

