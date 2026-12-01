---
name: codex-has-its-own-turn-end-banner
description: A "Response ready" banner can come from Codex's own Stop hook (~/.codex/hooks.json), not the Claude hooks; it rings only for sessions the user drives
metadata:
  type: reference
---

Codex has its own hook file, `~/.codex/hooks.json`, separate from Claude's `settings.json`, and its Stop hook fires at the end of EVERY Codex turn -- including the `codex exec` review helpers Claude sessions launch.
Until 2026-11-14 it was a copy of Claude's old inline hook and posted a bare "Response ready" titled "Claude Code", so a helper finishing read as a Claude session handing back while that session was still working (11 of 11 bare banners that day matched a Codex session's final timestamp to the second).

Since 2026-11-14 (the user chose this) the Stop hook runs `~/.codex/hooks/turn-end-banner.sh`, titled "Codex": it rings for the desktop app (inside ChatGPT.app) and the terminal `codex` (bare, `resume`, `fork`, or a prompt), and stays quiet for `codex exec` and the Claude plugin's `codex app-server`, judged by the OUTERMOST codex ancestor. Every verdict is logged to `~/.codex/log/turn-end-banner.log`; tests are `turn-end-banner.test.sh` beside it.

**How to apply:** when a chime is reported, read the macOS notification history (`~/Library/Group Containers/group.com.apple.usernoted/db2/db`) for the exact title and body first -- the body names the sender -- before reasoning from Claude's `hook-events.log`.
Changing a Codex hook's COMMAND marks it "modified" and Codex will not run it until trusted: read the new `currentHash` from `codex app-server` `hooks/list` and write it as `trusted_hash` under `[hooks.state."<key>"]` in `~/.codex/config.toml`. Editing the script the command calls needs no re-trust.
`~/.codex` is not under version control.
