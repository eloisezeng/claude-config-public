---
name: a-merge-queue-entry-looks-ejected-while-it-is-queued
description: GitHub clears autoMergeRequest when an entry enters the merge queue, so "queued and running" is field-for-field identical to "ejected"
metadata:
  type: reference
scope: global
---

GitHub CLEARS a pull request's `autoMergeRequest` at the moment the entry actually enters the merge queue, so a pull request that is OPEN with `autoMergeRequest == null` is either **ejected** or **queued and running its `merge_group` checks**, and nothing on the pull request distinguishes the two.

Measured 2026-11-20 on PR #629: a settle detector built on that condition reported EJECTED and stood down for 17 minutes while the entry sat at position 1 with every check green, and the merge landed on its own afterwards.

The queue itself is the only separating signal:

```graphql
query { repository(owner:"O", name:"R") {
  mergeQueue(branch:"main") { entries(first:20) { nodes { position state pullRequest { number } } } } } }
```

A SECOND separator, measured 2026-11-24 on PR #657 and cheaper than the queue query, is the pull request's own timeline: entering raises `AddedToMergeQueueEvent` and ejection raises `RemovedFromMergeQueueEvent`, so one `timelineItems(itemTypes: [ADDED_TO_MERGE_QUEUE_EVENT, REMOVED_FROM_MERGE_QUEUE_EVENT])` answers both directions on the object you are already fetching. On that pull request all seven checks were green, `autoMergeRequest` was null, and the entry had been added 5 minutes earlier with no removal event — a watcher keyed on the null field reported AUTO-MERGE-DISARMED, which would have meant re-arming `--auto` on an entry already in the queue.

**How to apply:** settle on `state != "OPEN"` for the merged case, and call it ejected only when the pull request is OPEN, `autoMergeRequest` is NULL **and** either a `RemovedFromMergeQueueEvent` exists or it is absent from the queue listing. Treat the null field alone as "in flight", never as a stand-down.

There are FOUR states, not three, and the fourth cost a second false reading the same evening: a pull request with auto-merge armed whose own checks have not gone green yet is open and NOT in the queue, because `--auto` only enqueues on green.
A predicate that reads "open and not queued" as ejected fires immediately on every freshly-enqueued pull request.
Control all four before arming — queued, auto-armed-but-not-yet-green, merged, and genuinely ejected — because each hand-written branch otherwise matches a substring of a running state ([[control-a-settle-detector-on-captured-output]]).
