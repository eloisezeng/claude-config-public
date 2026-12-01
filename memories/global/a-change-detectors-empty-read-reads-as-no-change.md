---
name: a-change-detectors-empty-read-reads-as-no-change
description: "A watcher that emits only when its reading CHANGES is silent for its whole lifetime when the reading is empty, because empty equals the empty initial value; make an unreadable read its own EVENT, and prove the probe against the live subject before arming, never against the shape you expect the API to have"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A change-detecting watcher is the standard shape for "tell me when this moves": read a value, print it when it differs from the last reading, exit on a terminal one.

```bash
prev=""
while :; do
  cur=$(probe)                      # <-- returns "" when the probe is WRONG
  [ "$cur" != "$prev" ] && { echo "$cur"; prev="$cur"; }
  printf '%s' "$cur" | grep -q TERMINAL && exit 0
  sleep 30
done
```

**The initial value of `prev` is the empty string, so an empty reading is indistinguishable from "nothing has changed".** A broken probe therefore produces a watcher that is *perfectly silent for its entire timeout* — and silence is exactly what "still running, nothing to report" looks like. The terminal check never fires either, because it is looking inside the same empty string. The failure is invisible at both ends.

**Measured 2026-11-12.** I armed a 30-minute monitor over a Fly deploy run with the predicate `gh-axi api ".../actions/runs/$run" | grep -E '^  (status|conclusion):'`. The *jobs* endpoint indents those keys by two spaces; the *single-run* endpoint does not indent them at all. The grep matched nothing, every reading was `""`, and the monitor expired after thirty minutes having delivered **zero events**. The deploy had in fact completed in six minutes, twenty-four minutes before the expiry I was waiting on, and I only found out by reading the run by hand after the expiry notice.

Three rules, in the order they would have caught it:

1. **An unreadable read is an EVENT, not a non-change.** `if [ -z "$cur" ]; then echo "PROBE READ NOTHING (attempt $i)"; fi` — one line, and it converts a silent half-hour into a first-poll complaint. A watcher may not fail open about its own instrument.
2. **Run the predicate once, by hand, against the live subject, before arming.** Not against a sibling endpoint, not against the shape the documentation implies, and not against your memory of the last time you used it. The whole bug here is one endpoint's indentation differing from another's in the same API.
3. **Make the terminal condition independent of the change condition.** Reaching a terminal state should exit even if the value never appeared to change, so a watcher cannot keep waiting for a transition it has already missed.

This is the change-detector instance of `[[absence-needs-a-probe-that-could-see-presence]]`: the probe had no control proving it could see presence, so its silence carried no information. It is also the reason a monitor whose expiry notice says "no events delivered" should be read as a *fault report about the watcher* rather than as news about the subject — see `[[a-tail-window-is-not-a-failure-report]]` for the same fail-open shape in failure reporting.
