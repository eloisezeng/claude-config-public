---
name: a-test-directory-may-be-reached-by-no-glob
description: A directory full of real tests may be run by NOTHING — check which package's glob reaches it before putting a test there, because a file nobody runs is green by never running
metadata:
  type: feedback
scope: global
---

A package can hold a real, well-written test directory that **no runner ever reaches**.
Before you put a new test file somewhere a plan, a spec, or an existing sibling file told you to,
measure which command's glob actually selects it.

The cheap measurement is two commands: print every package's `scripts` block, and grep the whole
checkout for the directory's own path.

```
python3 -c "import json;[print(f, json.load(open(f)).get('scripts')) for f in [...]]"
grep -rn '<the/test/dir>' --include='*.json' --include='*.mjs' --include='*.yml' .
```

**Why:** measured on your-extension-project 2026-11-30. `shared/test/` holds four substantial batteries, and
`shared/package.json` declares `{}` — no scripts at all. Nothing globs it. Every one of those
files runs only because somebody hand-wrote a one-line re-export shim in a sibling package
(`extension/test/unit/shared-formats.test.ts` is literally
`import "../../../shared/test/formats.test.ts";`). The shim is a **per-file** edge: it is written
once per battery and a new file in that directory gets no shim and therefore no run. A plan had
sent a new test there; placing it as written would have shipped a battery that never executed and
never reddened, which is indistinguishable from a passing one on every mechanical signal.

Two consequences worth carrying:

- **The fix is usually to move the test, not to add machinery.** Put it where its imports already
  resolve under a glob that already runs. The battery in question needed both
  `plugin/src/commands.ts` and `shared/src/rules.ts`; the server's `test:unit` glob already
  resolves both, so it moved there and needed no shim and no new module edge. Record the
  deviation from the plan in the commit message, with the measurement.
- **An inherited instruction naming a path is not evidence the path runs.** A spec or plan
  sentence is a CLAIM; the glob is the artifact.

This is the companion of [[replacing-a-list-with-a-glob-changes-the-set]], from the other
direction: that one is a pattern silently dropping members of a set it replaced, this one is a
directory that was never in any set to begin with. See also
[[a-test-first-red-in-a-globbed-suite-reddens-every-sibling]] for what the glob does once it
does reach you.
