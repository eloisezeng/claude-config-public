---
name: a-log-buffer-is-not-a-history-report-its-span-and-composition
description: "the logs show no X" is a claim about a RETENTION BUFFER, not about the past — report the buffer's SPAN and its COMPOSITION, because a buffer saturated by one high-frequency line (a health check) is structurally blind to anything rarer, and name the missing instrument as the finding
scope: global
metadata:
  type: feedback
---

A platform's "recent logs" command returns a **ring buffer**, and a buffer is not a history.
Reading one and reporting "there are no `X` events" states a fact about the buffer's span and contents while sounding like a fact about the system's past.
**Always report both numbers beside the conclusion: how long the buffer SPANS, and what it is made OF.**

The composition is the half that gets skipped and it is the half that usually decides the answer.
A buffer is filled by whatever logs most often, so **a health check on a short interval saturates it and makes every rarer event structurally unobservable** — not rare in the buffer, absent from it, with no diff line and no error to notice.
A fixed-size buffer plus a high-frequency line is a window too short to contain the thing you came for, whatever the retention policy claims.

**When the data you need is genuinely not collected, the finding is the MISSING INSTRUMENT, not the missing number.**
Do not substitute an invented value for an uncollected one, and do not report the question as answered.
Say which sources were checked and what each held, state whatever the CODE does bound (that part is measurable), classify the remaining quantity as a policy choice with its basis written down, and make "add the log that would measure it" an implementation task in the same change.

**Measured 2026-11-03, your-web-app.**
A drain ceiling was specified to be "chosen from real room durations rather than invented".
`fly logs -a your-web-app --no-tail` returned **100 entries spanning 12 minutes 15 seconds, every one of them a health-check request/response pair** — zero room events and zero distinct room codes — although the server does emit a structured per-room log line.
The analytics sent page views only and there was no database, so three sources held nothing.
What the code DID bound was measurable and useful: an empty room closes 600–660 s after its last player leaves (a 600 s constant plus up to one 60 s sweep period), while a room with one player connected has no cap at all.
The ceiling therefore shipped as an explicit policy number over a measured floor, plus a release-1 task to log room lifespans so the next revision measures instead of choosing.
