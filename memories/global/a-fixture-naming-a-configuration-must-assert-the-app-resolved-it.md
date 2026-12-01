---
name: a-fixture-naming-a-configuration-must-assert-the-app-resolved-it
description: A consumer that validates a configuration id rewrites a bad one to the same value it uses for "none", so reading the store afterwards cannot see the bad id — assert the app RESOLVED what the fixture ASKED for, both from one constant.
metadata:
  type: feedback
scope: global
---

A test fixture that names a configuration — a track id, a variant, a plan tier, a feature key — is making
a claim nothing checks: that the application accepted the name.
A validating consumer does not keep the bad value.
It rewrites the name it does not recognise to the same value it stores for "the user chose none", and
from that moment the two cases are one value in the store.

**Why:** the obvious precondition reads the configuration back out of the store after the load, and that
read answers identically for "no configuration was asked for" and "a configuration was asked for and
rejected". Measured 2026-11-27 on a planner's end-to-end file: three sites passed the track id
`"circuits"`, which no major offers — the real id is `circuits_electronics`. `majorOffersTrack` rejected
it, the app wrote `{"ee": null}`, and all three cases ran on the base major while their names said
otherwise. A precondition reading that key SURVIVED the mutant that restores the dead id, at exit 0,
because `null` was the honest answer for both. The fix made the same mutant exit 1 with 12 failures.

**How to apply:** hold the fixture's request in ONE constant, and assert that constant against what the
app resolved, never the resolution alone:

```js
const EE_CASE_TRACK = null;                       // what this file asks for
const assertTrackResolved = async (page, asked) => {
  const resolved = await page.evaluate(() => /* read the app's stored choice */);
  assert(resolved === asked, `asked ${JSON.stringify(asked)}, resolved ${JSON.stringify(resolved)}`);
};
```

The comparison is what carries the information: a rejected id differs from the constant, while "none"
equals it. Every site that names the configuration takes it from the one constant, so the mutant has a
single anchor and the compiler keeps the sites in step. When the dead id turns out to name a REAL
configuration under another spelling, do not simply adopt the spelling — the cases were verified under
the configuration they accidentally ran on, so file the uncovered one as its own lane and take its
expectation from the source of truth, never from the app's output —
`[[an-expectation-composed-from-the-subject-cannot-see-its-defect]]` ·
`[[a-sentinel-accessor-carries-two-meanings]]` ·
`[[a-presence-assertion-passes-on-the-apps-own-fallback]]` ·
`[[absence-needs-a-probe-that-could-see-presence]]`.
