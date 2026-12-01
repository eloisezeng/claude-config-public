---
name: a-settings-layer-reasserts-on-the-elements-own-events
description: a feature that writes a property on a shared element is overwritten milliseconds later by the settings layer re-applying it on that element's own play/load/focus events, so make the feature the authority the setting reads
metadata:
  type: feedback
scope: global
---

A feature that sets a property on a shared object — `playbackRate` on the page's video, `volume`,
`scrollTop`, a `className`, a connection's timeout — is usually not the only writer. A settings
layer typically re-applies the user's chosen value on that object's OWN lifecycle events
(`play`, `playing`, `load`, `focus`, `resize`, reconnect), so the write lands and is reverted a few
milliseconds later by a handler nobody was looking at.

The tell is that the feature appears to work for exactly the inputs where the recorded value happens
to EQUAL the current setting, which is the case every hand test starts from. Measured: a replay set
the video to the 0.5x the take was danced at, then called `v.play()`; `bindVideo`'s
`on(video, 'play', () => applySetting('speed'))` put it back to 1x on every press, so the sync rule
was broken for every take not danced at the current speed — which is most of the ones worth
replaying — while a take danced at the current speed looked perfect.

Writing the property harder does not fix it, and neither does writing it after the event: the
handler fires again on the next one. **Make the new feature the AUTHORITY the settings layer reads**,
as one function with no stored flag to keep in step:

    const rate = replayVideoRate() ?? speedFromLabel(liveValue('speed'));

Then RESTORE the setting when the feature's hold ends, after clearing the state the authority reads,
or the object keeps the feature's value with nothing on screen explaining it and no control saying
so.

Census the event handlers that write the same property BEFORE writing it (`grep -n '<property>'` is
enough, and it is one grep). No unit test catches this class: the clobber lives in an event binding
that only a real element dispatching real events exercises, so it is found in a browser or not at
all.
