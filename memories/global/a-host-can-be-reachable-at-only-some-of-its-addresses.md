---
name: a-host-can-be-reachable-at-only-some-of-its-addresses
description: A hostname whose DNS round-robins several addresses can be dead at some and alive at others, so git hangs 75 s and reads as "the service is down" while gh/curl on a sibling host succeed — test EACH address before believing an outage, and pin the live one in CONFIG, because a tool's own subprocess git calls never see your command-line flag
metadata:
  type: feedback
  scope: global
---

An unreachable host is a conclusion, and one timed-out call is not evidence for it.
Measured 2026-11-18 on this machine: `git fetch origin` failed with `Failed to connect to github.com port 443 after 75003 ms`, and the predecessor seat read that as GitHub being unreachable and handed its push, pull request and merge forward untouched — the whole remainder of its objective.
What was actually true: `dig github.com` returns ONE address per answer and round-robins them, `20.169.109.160` and `4.236.95.112` both timed out at 12 s, and `172.182.252.133` answered `200` in 0.32 s with the certificate validating normally, so it was genuinely the service.
`api.github.com` and the wider internet answered throughout, which is what makes this misread so easy: `gh pr view`, `gh pr create`, `gh api` and `gh run list` all worked perfectly while every `git` call to the same provider hung.

**The probe that settles it is per-ADDRESS, not per-host.**
Resolve the name repeatedly, then `curl -m 12 --resolve host:443:<addr> https://host/` for each distinct address and print the status and the time.
A mixed table is the diagnosis; a single hang is not. Reaching a SIBLING hostname proves nothing about the one that failed, because they are different addresses even inside the same provider's range — here the working `github.com` address and the working `api.github.com` address were in the same `/24` while two other ranges were dead.
A success with TLS verification left on is also what proves the address is the real service rather than something intercepting it, so never reach for `-k` to make the probe pass.

**Pin the live address in CONFIG, never on the command line.**
`git -c http.curloptResolve=host:443:<addr> fetch origin` works for the call you type, and it does not reach the git calls that a merge script, a pre-push hook or any other tool makes for itself — so the flag fixes your probe and leaves the thing you were actually trying to do broken.
`git config --local http.curloptResolve 'host:443:<addr>'` reaches all of them, including a scratch worktree the tool creates, because they all read the shared config.

**Say in the file why the address is there.**
A pinned address is a hand-written constant in a file no other session can see from its own window, and it goes stale the moment routing changes.
This one fails CLOSED — a dead pinned address refuses immediately and names the host, rather than silently answering wrong — which is why leaving it beat removing it while the outage lasted: without it every sibling session pays a 75-second hang per git call and can repeat the original wrong conclusion.
Write the reason, the measurement and the one-line `--unset` command as a comment above the entry, and file a lane, so removing it later is a decision somebody can actually make.
See [[absence-needs-a-probe-that-could-see-presence]] and [[a-control-must-match-the-probes-shape]]: "the service is unreachable" is an absence claim, and the probe that could see presence is the one that tries the other addresses.
