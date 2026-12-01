---
name: a-done-checks-scope-may-cover-one-item-of-the-objective
description: A handoff's declared done-check can test one item of a multi-item objective, so passing it is weak evidence about the rest — compare its scope to the objective's before treating it as the definition of done
metadata:
  type: feedback
scope: global
---

A handoff file's `done-check:` line is the close's definition of done, and the close runs it and refuses
on a non-zero exit. That makes it read as THE gate. Its SCOPE, however, is whatever its author could
express in one command, and on a multi-item objective that is routinely one item.

Measured 2026-11-30, your-extension-project wave 2 group 13: the objective was "fix every unowned item in your census
group" and the group held four items, while the declared check was
`! grep -q '^status: open' ~/.claude/ops/lanes/your-extension-project-a-templates-declared-destination-has-no-sender.md`
— a predicate about ONE lane, and the one item whose disposition was "stays parked". The three items
that carried the actual code could each have been skipped with the check still exiting 0, and the
parked item could have been satisfied by editing one word in a lane file.

So read the line at the start as the task says, then compare its scope to the objective's in writing.
Where the check is narrower, the evidence for the rest is yours to produce and to NAME — the commits,
the measured red per fix, the suite run on the merged tree — and the report says plainly which items
the gate did not speak for. A gate whose subject is a file YOU write is additionally a gate reading
its verdict from the gated party (`[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`), so it
cannot be the only evidence even for the item it does cover.

Do not widen or rewrite the inherited check to cover more: it is the predecessor's recorded
definition, and a close that refuses is information. Run it the turn you inherit it
(`[[a-declared-gate-command-may-never-have-been-run]]`), with a control that forces the opposite
answer, and report the gap rather than closing it by hand.
