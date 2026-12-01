---
name: a-user-named-key-must-be-defined-not-assigned
description: Writing a user-chosen string as an object key with plain assignment silently loses the entry when that string is `__proto__`, so define every such key as an own property instead
metadata:
  type: feedback
scope: global
---

When a key comes from text a person typed — a schedule tab's name, a label, a filename, a column
header — write it with `Object.defineProperty(target, key, {value, writable: true, enumerable: true,
configurable: true})`, never with `target[key] = value`.

**Why:** the dangerous half is DATA LOSS, not the prototype pollution a security scanner names.
`JSON.parse` yields an own `__proto__` key when a stored blob carries one, so such an entry is
reachable rather than theoretical; plain assignment then invokes `Object.prototype`'s setter instead
of writing a key, so the entry VANISHES and the object's prototype moves on the way past. A copy
loop written the same way drops a pre-existing `__proto__` entry, which inverts the promise such a
loop usually exists to make — measured in one appender whose whole contract was "every entry the
user already had comes out byte-identical".

**How to apply:** prefer defining the key over refusing the name, because a refusal costs a real
person their save for a string the product let them type; prefer it over `Object.create(null)` too,
wherever the object is handed to code that may call `obj.hasOwnProperty(…)`, which throws on a
null-prototype object. Read membership with `Object.prototype.hasOwnProperty.call(obj, key)`, which
is already correct for an own `__proto__`. Prove it with a fixture built by `JSON.parse` rather than
by an object literal, since a literal's `__proto__` sets the prototype and never creates the key the
real stored value has — see `[[a-fixtures-identity-can-collide-with-a-product-sentinel]]` for the
neighbouring class where a fixture's own identity decides the outcome.
