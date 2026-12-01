---
name: a-mark-left-in-an-accumulating-store-must-name-its-subject
description: A marker dropped in a store that accumulates one entry per subject must name its subject, because a later reader finds it beside a different subject
metadata:
  type: feedback
scope: global
---

A marker left in a store that ACCUMULATES — a browser history stack, a queue, an append-only log, a
directory of stamps — is read later beside whatever subject happens to be current, not beside the
one that wrote it.
So a mark meaning only "something of mine was here" fires the action against the wrong subject, and
the test that would catch it passes for the wrong reason, because within one run the subject is
usually the same one.

**Why:** the store's lifetime is the SESSION's, while the mark's meaning is about ONE subject. One
browsing session accumulates one marked history entry per confirmed lesson; a pop lands on the mark
left by a song finished half an hour ago, and an unnamed mark then re-asks about whichever lesson is
open now. That is the same defect as reading an app's own "Back" pill as the browser's Back button,
arriving by a different door, and I shipped it in the first draft of the fix for exactly that
defect.

**How to apply:** put the subject's identity IN the mark (`{ your-project: MARK, lesson: videoUrl }`, never
a bare `true` under a key), and gate the predicate on the LIVE subject rather than on the mark
alone, so the two have to agree — `historyEntryAsksForTheOne(state, lessonNowOpen)`. A bare `true`
also cannot say "not mine" about another writer's state object on the same origin, so the mark is a
string under a named key. Give the predicate a row per disagreement: the mark for the open subject,
the mark for a DIFFERENT subject, the mark with no subject open, another writer's object, and a bare
`true` under the same key. Related: [[an-armed-watcher-holds-its-boot-config]] is the mirror rule
for the other side — a CONTROL may never name a subject that can move, while the MARK must.
