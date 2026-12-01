---
name: an-alerts-cooldown-must-name-the-episode-not-the-condition
description: A notification cooldown keyed on the CONDITION silently suppresses the first alert of a NEW incident for the whole window after an old one resolved — key it on the episode, identified by the first failure after the last success, and check what the dedupe key actually is rather than what the copy claims
scope: global
metadata:
  type: feedback
---

A reminder window and an incident are different things, and a cooldown keyed on the condition conflates them.
"Repeats at most every 6 hours while X is wrong" is a statement about ONE incident.
If the dedupe key is the condition — the alert kind, a NULL scope, a bare metric name — then the window outlives the incident, and the next incident's **first** notification is suppressed by the previous incident's **last** one.
Nobody is told about the new problem, the copy still truthfully describes a reminder policy, and no artifact records the suppression as anything but a cooldown working.

**Why it hides:** the failure needs a recovery in the middle, so every test that keeps one incident open passes, and so does every test of the cooldown itself.
The reminder case and the suppression case are byte-identical from the sender's side.
It also reads as correct to anyone checking the copy against the policy, because the copy is about reminders and the defect is about episodes.

**How to apply:**
- **Read the dedupe key out of the query, not out of the prose.** Print the actual `WHERE` clause or the actual cache key. A scope column that every caller leaves NULL is not a scope; it is a constant, and a constant makes the key the condition.
- **Identify the episode as the first failure after the last success**, and carry that identity on every notification in the episode. A stable string is enough (`JSON.stringify(['storage-blind-episode', firstFailureAt])`). Reminders inside one episode then share a key and the window still governs them; a new episode after a recovery carries a different key and is not suppressed.
- **This needs durable per-observation rows, which is usually the real gap.** You cannot name the first failure after the last success unless each check is recorded. A counter cannot answer it, and a counter does not survive a restart; rows do, and the streak, the last good reading and the episode identity are all then derived from the same rows and cannot disagree.
- **Look for the mechanism before building one.** A sibling alert in the same file usually already solves this, because the problem is generic. (Measured: an agent-health alert in the same module had `unhealthyCompanyEpisodeScope`, a JSON tuple of exactly this shape, and the storage alerts beside it passed no scope at all.)
- **Test in the direction that SUPPRESSES.** Queue the alert, write the recovery **before** the sender's act-time callback runs, and assert no send and no sent-event row. A guard proved only in the direction that permits may be a constant `true` — which is what the code under review literally was.
- **A retry floor is a different key on purpose, and that is worth documenting rather than "fixing".** A delivery channel that failed minutes ago is just as likely to fail now, whichever episode is asking, so ignoring episode scope there is correct. Pin it with a test so the next reader sees a decision instead of an oversight.

Measured (2026-11-09): `sendOpsAlertsBounded`'s cooldown read `(kind, scope, companyId, since)` while both storage alerts passed `scope: undefined`.
A review lens raised it, and reading the query confirmed it before any fix: after a resolved storage incident, a new three-failure episode would have been silent for six hours.
The same change needed a new per-check table before the episode could be named at all, which is the usual order — the identity is unavailable because the observations are not stored.

