---
name: a-verification-gate-must-choose-its-own-subject
description: A done-check reading "whatever the product is producing right now" measures the hour, not the deploy, and its COULD-NOT-TELL is indistinguishable from a broken one
metadata:
  type: feedback
  scope: global
---

A verification gate must name the subject it asks about. One that reads whatever the system happens
to be producing at the moment it runs is measuring the HOUR, not the change — and the verdict it
returns in the quiet hours, `UNREADABLE` / `COULD NOT TELL`, is byte-for-byte what a genuinely
broken deploy returns. The gate is then unable to decide the thing it exists to decide, precisely
when someone is relying on it.

**Why:** most pipelines are idle most of the time, and idleness is correct behaviour. Measured
2026-11-19: a gate for the daily `.net`/`.org` buyer-check email read the first report its scan
produced, and the live decision at 03:10 UTC was `{"kind":"wait","reason":"no-scoring-today"}` — the
product working perfectly. The gate reported COULD-NOT-TELL about a deploy that was entirely
correct, and "could not tell" is never a pass. The probe it drove ALREADY took a named-day argument,
added for exactly this reason; the gate simply did not use it.

**How to apply:**
- Give the probe a subject the gate CHOOSES — a specific day, record, id or fixture — and assert
  what the deployed code renders for that subject. Default it to something that always exists
  (yesterday, the newest closed record), never to "now".
- Keep reading the live artifact when there IS one, because only the real output proves the renderer
  places the value in the message. Report its absence as a `note` that sets NO flag: an absence is a
  fact about the hour.
- Distinguish three outcomes, never two: pass, fail, and could-not-read. Then make sure the quiet
  hours land in `pass`, not in could-not-read.
- A gate that greps source for a forbidden token will match its own documentation stating the
  contract — strip comments first, and control the strip in BOTH directions, because the dangerous
  failure is a false ABSENCE. See [[a-mention-is-not-a-property]].
- Run the gate against the real target the turn you write it, and again after the deploy. Reading it
  proves nothing: all three defects found here read correctly.

Related: [[a-declared-gate-command-may-never-have-been-run]] ·
[[a-gate-may-not-read-its-verdict-from-the-gated-party]] ·
[[absence-needs-a-probe-that-could-see-presence]] · [[verify-claims-against-artifacts]]
