---
name: a-browser-suite-invoked-directly-skips-its-build
description: A browser suite usually gets its build from the package script that wraps it (`test:e2e` = `build && playwright test`), so running the runner directly measures a STALE artifact and a source fix reads as unchanged or as a hang — check the build's timestamp and grep the built file for the token your change added before believing any browser verdict
scope: global
metadata:
  type: feedback
---

A browser suite tests a BUILT artifact, and the build is almost never the runner's job.
It lives in the package script that wraps it: `"test:e2e": "npm run build && playwright test"`.

So `npx playwright test <spec>` runs the suite against whatever the last build left on disk.
A source fix is then invisible, and the failure does not say so: the old artifact fails in its own old way, or the run simply HANGS, because a half-updated pair of artifacts can deadlock in ways neither version does alone.

**The check costs one command.** Before trusting any browser verdict, grep the built file for a token your change introduced — a renamed function, a new string, the enum case you added — and read the build directory's mtime.
`ls -la dist/` and `grep -o '<new token>' dist/<entry>.js` settle it.

**Read a hang in a browser suite as a stale-artifact candidate first**, ahead of any product hypothesis, whenever the previous run of the same spec completed.
Three runs of mine timed out at 90 s against a build made before the fix; one rebuild turned the same spec green in 11.8 s.

This is the same class as `[[a-mutant-must-arm-where-the-consumer-reads]]`: the artifact that ACTS is not the one you authored.
It also cuts the other way — a spec that bundles its own harness from SOURCE at test time does not read the build at all, so one tree can hold two consumers reading two different artifacts, and a mutation armed in one proves nothing about the other.
