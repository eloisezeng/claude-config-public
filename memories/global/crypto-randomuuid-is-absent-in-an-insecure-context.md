---
name: crypto-randomuuid-is-absent-in-an-insecure-context
description: `crypto.randomUUID` is specified SECURE-CONTEXT only, so it is undefined on a plain http:// page while `crypto.getRandomValues` works everywhere — code that runs in whatever page the user is on (a content script, an injected widget, a third-party tag) throws at its top level, registers no listener, and the caller sees a CONNECTION error naming nothing; no Node test can see it, because Node has the function
scope: global
metadata:
  type: reference
---

`crypto.randomUUID()` carries `[SecureContext]` in the WebCrypto specification.
On `https://` and `localhost` it exists; on a plain `http://` page it is `undefined`, and calling it throws `crypto.randomUUID is not a function`.

`crypto.getRandomValues()` has no such restriction and works in every browsing context, so a version-4 UUID built from 16 random bytes (byte 6 high nibble `4`, byte 8 top two bits `10`) is the portable mint.

**Why this class is expensive.** Code that runs inside a page the user chose — a browser extension's content script, an injected widget, an embedded tag — meets whatever scheme that page was served over.
A throw at the module's top level means the rest of the module never runs, so a message listener is never registered, and the caller's error is about the CHANNEL rather than the cause: Chrome answers `Could not establish connection. Receiving end does not exist.`
That reads as an injection failure or a manifest problem, and the real cause is one function on one line.

**Why no unit test catches it.** Node provides `crypto.randomUUID`, so every unit test of the minting code passes.
Only a browser test on an `http://` fixture reproduces it.
To pin it from a unit test, SHADOW the property on the instance — `Object.defineProperty(globalThis.crypto, "randomUUID", { value: undefined, configurable: true })` — because Node keeps it on `Crypto.prototype`, so `Reflect.deleteProperty` on the instance is a no-op and the inherited function remains.
Assert the shadow took effect in the same row; that control is what reveals the no-op delete.

The same restriction governs `crypto.subtle`, so any code signing, hashing or encrypting inside a page has the identical exposure.
