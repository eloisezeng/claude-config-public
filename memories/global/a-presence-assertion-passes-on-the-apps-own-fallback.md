---
name: a-presence-assertion-passes-on-the-apps-own-fallback
description: Asserting that a surface RENDERED cannot tell your subject from the app's default, which renders the same surface; assert the subject's identity, or the failure surfaces later at an unrelated line.
metadata:
  type: feedback
scope: global
---

An assertion that a surface is PRESENT is satisfied by whatever the app renders when your subject
is missing — and a well-built app always renders something. A default record, an empty state, a
placeholder, a cached predecessor: each of them paints the element your locator is waiting for.

So the check reads green while the subject is gone, and the failure surfaces further down at
whichever line happens to read the subject's own data. That line then accuses something unrelated.
Measured: a migration spec waited for `[data-testid="yt-embed"]` and called that proof the migrated
lesson had been restored. The lesson had been DELETED at load; the app fell through to its bundled
default, which is an embed too, so the iframe was there. The test failed eight lines later on
`your-project:lastLesson`'s `videoUrl` reading `null`, which reads as "the migration did not re-key" and
sent a session hunting the migration code. Strengthened to read the live embed's own videoId, the
same input fails at the right line with `Expected "dQw4w9WgXcQ", Received "uJUBq1jDp4I"` — the
default's id, which names the fall-through outright.

**The rule.** Before asserting that a surface exists, ask what the app draws there when your subject
is absent. If the answer is anything but nothing, the presence check is not an assertion about your
subject, and the repair is to assert the subject's own IDENTITY on that surface — its id, its title,
its key — not merely the element's existence. Most codebases already have the reader: here a sibling
spec had used `liveEmbedVideoId` for exactly this reason, so the discriminator was one import away.

This is the mirror of [[absence-needs-a-probe-that-could-see-presence]]: presence needs a probe that
cannot be satisfied by the WRONG presence. It is also why an assertion is only worth the alternatives
its fixture makes reachable — [[plan-assertions-need-reachable-alternatives]].
