---
name: settle-an-ordering-question-on-one-clock-in-one-process
description: "Does A happen before B?" across two observation surfaces cannot be answered by two separate samplings — put every timestamp in ONE process on ONE clock, and keep polling both surfaces past the first answer, because the interesting fact is usually the SIZE of the gap
scope: global
metadata:
  type: feedback
---

A question of the form "does A happen before B?" looks like two observations and is not.
**Two separately-sampled surfaces cannot establish an order**, because each sample carries its own latency, its own clock and its own polling period, and the difference between them is exactly the quantity in dispute.
The fix is mechanical and cheap: **write one script, in one process, that observes BOTH surfaces and stamps every event against one `T0`.**
Then the ordering is a measurement rather than an inference, and the gap is a number you can quote.

Three rules that make the shape work:

- **Keep sampling past the first answer.** The decision-relevant fact is almost never "A came first" but "A came first *by how much*", and a script that exits on the first observation throws that away.
- **Keep an independent liveness signal running throughout**, so you can tell a surface that went *silent* from one that went *away*. A heartbeat whose replies simply stop is what separates "the service died" from "the client has not noticed yet".
- **Run a control in the same shape first** (see `[[a-control-must-match-the-probes-shape]]`): if the system can produce the effect for an unrelated reason, the ordering proves nothing.

**Measured 2026-11-03, your-web-app draining-deploy lab (Fly.io), measurements 4 and 8.**
The question was whether a forced `machine destroy` closes an established websocket before the machine leaves the platform's inventory — a review finding rested on it.
One Node script held a real Socket.IO websocket, ran the destroy, and polled the inventory, all on one clock: **destroy issued at t+6.18 s, machine absent from the inventory at t+7.35 s, the CLI printed "has been destroyed" at t+8.44 s, and the client's `disconnect` fired at t+15.28 s.**
Separate samplings would have given "gone" and "closed" with no defensible order and no 7.9-second gap.

The heartbeat is what made the result *correct* rather than merely ordered: the client asked once a second and **received zero replies after the destroy**, which proved service ended immediately and the 9.1 s was the browser's notification lag, not a player still being served.
Without it the obvious and wrong reading — "the check can pass while someone is still playing" — would have survived, and the design would have grown a guard against a hazard that does not exist.
The control mattered too: the fleet's config carried `autostart: true`, so before concluding a forced request had started a stopped machine, six ordinary requests were shown to land elsewhere and leave it stopped.
