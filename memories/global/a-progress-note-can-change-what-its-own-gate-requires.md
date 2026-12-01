---
name: a-progress-note-can-change-what-its-own-gate-requires
description: Where a gate DERIVES its requirement list by parsing the brief you write progress into, your prose is an input to the gate — mentioning a sibling's key in the parsed syntax adds a requirement nobody owns, and the gate fails closed on it
metadata:
  type: feedback
scope: global
---

A gate that derives its requirement list from a document — "every backtick-quoted lane key in this brief", "every `TODO:` line in the plan", "every heading under Tasks" — turns that document into CODE.
If the same document is also where you are told to write progress, then your prose is an input to the gate, and the instruction to record progress and the instruction to satisfy the gate are in tension with nothing naming it.

So before appending to any such file, find the gate's PARSER and read what it matches.
Then name anything outside your own scope in a form the parser cannot see — plain text where it wants backticks, a different prefix, a paraphrase — and leave a warning in the file for the next writer, because the next writer is as likely to be a fresh seat as to be you.

**Measured (2026-12-01, your-extension-project wave-3 G5).**
My brief listed four lanes, each backticked, and `lanes_of_group` in the acceptance gate derived the group's requirements as "every backtick-quoted lane key in the brief that resolves to a readable lane file" — a deliberate design, whose comment reads "a lane added to or removed from a brief moves the census at the next run."
A progress note of mine mentioned a SIBLING coordinator's lane in backticks while explaining why it did not apply.
G5's census silently went from four lanes to five, and the close refused with "has no criterion; failing closed" — correctly, because the fifth lane is nobody's requirement in this group.

The gate was right and the document was wrong, so the repair went in the document: un-backtick the one foreign key, and add a paragraph telling the next appender that backticks here change the census.
Reaching for an override, or adding a criterion for someone else's lane, would both have been the gate widened to go green.

**It then happened a SECOND time, one write later, to the seat that had just written the warning.**
The next progress note opened a residual lane and named it in backticks; that lane file now existed, so the census counted it and the gate reddened again.
Treat this as the measurement that matters: a warning at the BOTTOM of a file people append to is read after the append, which is too late.
Put the warning immediately under the "append below this line" marker, and re-run the gate after every append to that file rather than only before the close.
Note also what the failure is NOT: it is a fail-CLOSED refusal with the cause named in its own output, which is the behaviour you want — the costly version of this bug is a parser that silently DROPS a requirement instead.

Related: [[a-gate-may-not-read-its-verdict-from-the-gated-party]] is the stronger form of the same hazard — here the gated party does not author the verdict, but it does author the QUESTION LIST, which is close enough to be worth checking every time.
See also [[a-progress-write-quarantines-the-panel-it-reports-on]] for the other way a progress write disturbs its own measurement, and [[an-exclusivity-claim-is-falsified-by-the-population-growing]] from the same lane.
