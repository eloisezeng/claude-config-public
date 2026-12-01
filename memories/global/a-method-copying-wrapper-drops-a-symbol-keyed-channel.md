---
name: a-method-copying-wrapper-drops-a-symbol-keyed-channel
description: A recording or spying wrapper built by copying the documented methods silently drops any SYMBOL-keyed channel its subject uses, and a well-built fake hides exactly such a channel on purpose so that a documented-surface sweep cannot see it — so the wrapper's objects are REFUSED by the one entry point that reads it, and the harness a predecessor recommended for the property turns out never to have been usable on it; copy symbols with Reflect.ownKeys and record them too
scope: global
metadata:
  type: feedback
---

A test double that wraps a real dependency to record calls is usually written by listing the methods and forwarding each one:

```js
return { first: (...a) => { seen.push(row); return bound.first(...a); }, run: ..., all: ... };
```

That is correct for every call the documented surface makes and **wrong for any channel keyed by a Symbol**.

A carefully built fake hides an internal channel behind a `Symbol` precisely so that `Object.keys` and every "the surface is exactly these four names" assertion cannot see it — for example a batch entry point that needs each statement's own text and bindings, which it cannot get from the public methods. The wrapper then hands that entry point objects lacking the symbol, and it REFUSES them: "takes prepared statements from prepare()". The failure is not subtle, but its cause reads as a defect in the code under test rather than in the harness.

Copy the symbols, and record through them:

```js
for (const key of Reflect.ownKeys(bound)) {
  if (typeof key !== "symbol") continue;
  recorded[key] = (...a) => { seen.push({ ...row, call: "batch" }); return bound[key](...a); };
}
```

**Expect an inherited recommendation to be wrong about this.** A predecessor who names a recording harness as "the one your order property needs" may never have run it against the entry point in question, because their own code did not use it. Run the harness against the real call before building the assertion on it, and extend the harness rather than abandoning it — the recorded symbol call is usually the only thing that can see the property at all.

See also [[a-mention-is-not-a-property]].
