#!/usr/bin/env bash
# Tests for the turn-end chime (lib/session-is-done.mjs) and the question-round guard
# (hold-questions-while-work-runs.mjs), which share one definition of "own work still running".
#
# Chime rule (the user, 2026-11-14): ring when the session is done and nothing is left for Claude to
# do -- i.e. it did not hand off. Positive controls are shapes of real logged turn ends: a ❓ round
# posted beside a running shell that retried a vendor page (2026-11-02), and "The state is
# **RUNNING**" (2026-11-13), the sentence form a first pattern missed. Task field layout is copied
# from the real Stop payload; wording is generic because this file publishes.
set -uo pipefail
DIR="${HOOKS_DIR:-$HOME/dotfiles/claude/hooks}"
HOOK="$DIR/hold-questions-while-work-runs.mjs"
CHIME="$DIR/lib/session-is-done.mjs"
fails=0
ok() { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }

ROUND='Findings so far.\n\n❓ **Q1** - **Fee placement**: Where should the fee show?\n\n➡️ On the card.\n\nState: BLOCKED until you answer Q1.'
SHELL_TASK='{"id":"bn9pj0ogb","type":"shell","status":"running","description":"Retry a vendor page with backoff","command":"bash fetch.sh"}'
AGENT_TASK='{"id":"a1","type":"subagent","status":"running","description":"Research a question"}'
ARTIFACT_MON='{"id":"m1","type":"monitor","status":"running","description":"live updates for artifact https://claude.ai/artifact/X"}'
PROGRESS_MON='{"id":"m2","type":"monitor","status":"running","description":"progress of the zone run"}'
DONE_TASK='{"id":"s2","type":"shell","status":"completed","description":"Fetch a page"}'

payload() { # $1=message (\n escapes)  $2=tasks JSON  $3=stop_hook_active  $4=crons JSON
  printf '{"session_id":"t","hook_event_name":"Stop","stop_hook_active":%s,"last_assistant_message":"%s","background_tasks":%s,"session_crons":%s}' \
    "$3" "$1" "$2" "${4:-[]}"
}
run_hook()  { payload "$1" "$2" "$3" | node "$HOOK" 2>/dev/null; echo $?; }
run_chime() { payload "$1" "$2" "${3:-false}" "${4:-[]}" | node "$CHIME" 2>/dev/null; echo $?; }
check() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (got $2, want $3)"; fi; }

echo "guard (2 = round sent back, 0 = stands)"
check "POSITIVE CONTROL: round beside a running shell"        "$(run_hook "$ROUND" "[$SHELL_TASK]" false)" 2
check "round beside a running subagent"                       "$(run_hook "$ROUND" "[$AGENT_TASK]" false)" 2
check "round beside a progress monitor"                       "$(run_hook "$ROUND" "[$PROGRESS_MON]" false)" 2
check "round beside an artifact live-update monitor stands"   "$(run_hook "$ROUND" "[$ARTIFACT_MON]" false)" 0
check "round beside a finished shell stands"                  "$(run_hook "$ROUND" "[$DONE_TASK]" false)" 0
check "round with nothing running stands"                     "$(run_hook "$ROUND" "[]" false)" 0
check "report with no round beside a running shell"           "$(run_hook 'Progress.\n\nState: RUNNING' "[$SHELL_TASK]" false)" 0
check "second pass (stop_hook_active) never loops"            "$(run_hook "$ROUND" "[$SHELL_TASK]" true)" 0
check "unreadable stdin fails open"                           "$(printf 'not json' | node "$HOOK" 2>/dev/null; echo $?)" 0

echo "chime (0 = ring, 1 = quiet, 2 = unreadable -> caller rings)"
check "finished report, no state line, nothing running"       "$(run_chime 'result: the fix is live.' "[]")" 0
check "State: BLOCKED rings"                                   "$(run_chime "$ROUND" "[]")" 0
check "needs input with nothing running rings"                 "$(run_chime 'needs input: the token.' "[]")" 0
check "State: done rings"                                      "$(run_chime 'State: **done.** Nothing is waiting on you.' "[]")" 0
check "only an artifact live-update monitor: rings"            "$(run_chime 'result: done.' "[$ARTIFACT_MON]")" 0
check "State: RUNNING is quiet"                                "$(run_chime 'Waiting on CI.\n\nState: RUNNING' "[]")" 1
check "POSITIVE CONTROL: 'The state is **RUNNING**' is quiet"  "$(run_chime 'The state is **RUNNING**. A wait ends soon.' "[]")" 1
check "State: HANDED OFF is quiet"                             "$(run_chime 'Dispatched.\n\nState: HANDED OFF' "[]")" 1
check "claude attach with no state line is quiet"              "$(run_chime 'Open it:\nclaude attach 1a2b3c4d' "[]")" 1
check "last state wins: attach line then BLOCKED rings"        "$(run_chime 'claude attach 1a2b3c4d\n\nState: BLOCKED on Q1.' "[]")" 0
check "last state wins: RUNNING then BLOCKED rings"            "$(run_chime 'State: RUNNING earlier.\nState: BLOCKED on Q1.' "[]")" 0
check "running shell is quiet even beside needs input"         "$(run_chime 'needs input: the token.' "[$SHELL_TASK]")" 1
check "round beside a running shell is quiet"                  "$(run_chime "$ROUND" "[$SHELL_TASK]")" 1
check "progress monitor running is quiet"                      "$(run_chime 'result: done.' "[$PROGRESS_MON]")" 1
check "scheduled wake-up is quiet"                             "$(run_chime 'result: done.' "[]" false '[{"id":"c1"}]')" 1
check "empty message is unreadable"                            "$(run_chime '' "[]")" 2

[ "$fails" -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
