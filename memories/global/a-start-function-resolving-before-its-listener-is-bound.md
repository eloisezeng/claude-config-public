---
name: a-start-function-resolving-before-its-listener-is-bound
description: An async start/boot that resolves before its socket, pool or watcher is actually bound reports success too early AND turns a bind failure into an unhandled crash that names nothing — await the bind event, release every handle on that failure path, and make close idempotent, because the host sends two stop signals
scope: global
metadata:
  type: feedback
---

An `async function boot()` that calls `serve()`, `listen()`, `connect()` or `watch()` and then returns is reporting a future, not a fact.
The handle is bound on a later turn of the event loop, so the caller's next line runs while nothing is listening yet.

**Two defects live in that one gap, and they point in opposite directions.**

The success side lies early: the line after `await boot()` prints "listening on <address>" before anything is, which is the sentence an operator reads in the logs to decide the deployment worked.

The failure side is worse, because the failure arrives as an `error` EVENT on the handle after the promise has already resolved.
Nothing is awaiting it, so it surfaces as an unhandled error that ends the process, and the one fact worth having — the address that was already taken — is in a message nobody caught.
In a hosted container that is a restart loop whose log says nothing about the cause.

**Measured (your-extension-project, 2026-11-28).** `boot()` resolved before the socket was bound. A standalone probe printed `bare listening: false` immediately after the call, which is what named the defect; no test had caught it, because every test used a free port and the happy path is correct. The repair is three parts:

```ts
async function bound(running: Running): Promise<void> {
  if (running.server.listening) return;                 // already bound: nothing to wait for
  await new Promise<void>((resolve, reject) => {
    running.server.once("listening", () => resolve());
    running.server.once("error", (error: NodeJS.ErrnoException) => {
      reject(new Error(error.code === "EADDRINUSE"
        ? `something is already listening on ${at}, so this server cannot start`
        : `this server could not listen on ${at}: ${error.message}`));
    });
  });
}
```

1. **Await the bind, and name the address in both refusals.** `EADDRINUSE` deserves its own sentence, because it is the one an operator can act on.
2. **Release every handle on that failure path.** The store, the socket and any timer were opened before the bind failed, so a `catch` that rethrows without closing them leaves a process that cannot exit. Nothing between `serve()` and `bound()` may be awaited, or a rejection escapes the `try`.
3. **Make `close` idempotent.** A hosted machine sends SIGINT and then SIGTERM, and `server.close()` on an already-closed socket answers with an error — so a clean shutdown reports itself as a failure unless a flag guards it. Pin it with a test that closes twice.

**The general rule: a positive control for this class has to take the resource first.** A test on a free port exercises only the resolve path and is structurally blind to both defects. The control is a second listener on the same port, asserted to refuse with the address in the message — which also catches the case where the refusal is raised but the handles leak, because the test's own teardown then hangs. See `[[a-resource-freed-only-on-the-success-path-hangs-on-failure]]` for the same shape in release rather than acquisition, and `[[absence-needs-a-probe-that-could-see-presence]]` for why the probe that printed `listening: false` was worth writing before the fix.
