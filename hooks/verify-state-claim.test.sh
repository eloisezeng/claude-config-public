#!/usr/bin/env bash
# Tests for verify-state-claim.mjs.
#
# The positive control is the ACTUAL mistake of 2026-11-03: a turn ending "State: RUNNING" with
# nothing dispatched. If this file ever stops failing on that input, the hook has stopped working.
set -uo pipefail
HOOK="$HOME/dotfiles/claude/hooks/verify-state-claim.mjs"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
fails=0
ok() { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }

# ---- the pure decision, every branch -------------------------------------------------------
node --input-type=module -e '
import { verdict } from "'"$HOOK"'"
const cases = [
  [{claimsRunning:true,  liveProcs:0, pendingCalls:0, measured:true },  true,  "claim with no evidence BLOCKS"],
  [{claimsRunning:true,  liveProcs:1, pendingCalls:0, measured:true },  false, "claim with a live process allows"],
  [{claimsRunning:true,  liveProcs:0, pendingCalls:1, measured:true },  false, "claim with a pending call allows"],
  [{claimsRunning:false, liveProcs:0, pendingCalls:0, measured:true },  false, "no claim allows"],
  [{claimsRunning:true,  liveProcs:0, pendingCalls:0, measured:false }, false, "unmeasured FAILS OPEN"],
]
let bad = 0
for (const [input, wantBlock, label] of cases) {
  const got = verdict(input).block
  if (got !== wantBlock) { console.log(`  FAIL ${label}: got block=${got}`); bad++ }
  else console.log(`  ok   ${label}`)
}
process.exit(bad === 0 ? 0 : 1)
' || fails=$((fails+1))

# ---- end to end, against a real transcript file ---------------------------------------------
mk_transcript() { # $1=path  $2=final assistant text
  printf '%s\n' "$(node -e 'console.log(JSON.stringify({message:{role:"user",content:[{type:"text",text:"go"}]}}))')" > "$1"
  node -e 'const t=process.argv[1];console.log(JSON.stringify({message:{role:"assistant",content:[{type:"text",text:t}]}}))' "$2" >> "$1"
}

# POSITIVE CONTROL: the 2026-11-03 mistake, verbatim in shape.
mk_transcript "$TMP/a.jsonl" "The work is done.

**State: RUNNING.** Waiting for the worker to consume the grants."
printf '{"transcript_path":"%s","session_id":"no-such-session-%s"}' "$TMP/a.jsonl" "$$" \
  | node "$HOOK" >/dev/null 2>"$TMP/a.err"; ec=$?
if [ "$ec" -eq 2 ] && grep -q "no live background process" "$TMP/a.err"; then
  ok "POSITIVE CONTROL: a RUNNING claim with nothing dispatched is refused (exit 2)"
else
  bad "POSITIVE CONTROL did not fire (exit $ec): $(cat "$TMP/a.err")"
fi

# NEGATIVE CONTROL 1: same claim, but a live process carries the session id.
SID="live-session-$$"
# The control must reproduce the PROBE'S SHAPE, not merely its components. `sh -c "VAR=x cmd"`
# execs straight into `cmd`, so the assignment lands in the environment and VANISHES from argv —
# the first version of this control did that and failed while the hook was correct. The harness's
# real background shells keep the id in argv because they are a `&&`/`;` chain the shell cannot
# exec away, so the control is one too.
/bin/sh -c "export CODEX_COMPANION_SESSION_ID='$SID'; sleep 30" & SLEEPER=$!
sleep 0.3
printf '{"transcript_path":"%s","session_id":"%s"}' "$TMP/a.jsonl" "$SID" \
  | node "$HOOK" >/dev/null 2>"$TMP/b.err"; ec=$?
kill "$SLEEPER" 2>/dev/null
[ "$ec" -eq 0 ] && ok "NEGATIVE CONTROL: a live process for this session allows the turn" \
                || bad "a live process should allow, got exit $ec: $(cat "$TMP/b.err")"

# NEGATIVE CONTROL 2: a turn that claims nothing is never touched.
mk_transcript "$TMP/c.jsonl" "Here is the answer. Nothing is running and the next step is yours."
printf '{"transcript_path":"%s","session_id":"no-such-session-%s"}' "$TMP/c.jsonl" "$$" \
  | node "$HOOK" >/dev/null 2>&1; ec=$?
[ "$ec" -eq 0 ] && ok "NEGATIVE CONTROL: a turn with no RUNNING claim is allowed" \
                || bad "a claimless turn should allow, got exit $ec"

# NEGATIVE CONTROL 3: BLOCKED and HANDED OFF are not RUNNING.
for state in "**State: BLOCKED** on a decision only the user can make." "**State: HANDED OFF** to seat 1a2b3c4d."; do
  mk_transcript "$TMP/d.jsonl" "$state"
  printf '{"transcript_path":"%s","session_id":"no-such-%s"}' "$TMP/d.jsonl" "$$" | node "$HOOK" >/dev/null 2>&1
  [ $? -eq 0 ] && ok "NEGATIVE CONTROL: ${state:0:26}… is allowed" || bad "$state was refused"
done

# NEGATIVE CONTROL 4: fail OPEN on an unreadable transcript, never refuse on a blind spot.
printf '{"transcript_path":"%s/does-not-exist.jsonl","session_id":"x"}' "$TMP" \
  | node "$HOOK" >/dev/null 2>&1; ec=$?
[ "$ec" -eq 0 ] && ok "fails OPEN when the transcript cannot be read" \
                || bad "an unreadable transcript must not refuse, got exit $ec"

# NEGATIVE CONTROL 5: never speak twice.
printf '{"transcript_path":"%s","session_id":"no-such-%s","stop_hook_active":true}' "$TMP/a.jsonl" "$$" \
  | node "$HOOK" >/dev/null 2>&1; ec=$?
[ "$ec" -eq 0 ] && ok "allows unconditionally on the second pass (no loop)" \
                || bad "stop_hook_active must allow, got exit $ec"

# ---- MUTANT: break the claim detector; the positive control must stop firing ------------------
cp "$HOOK" "$TMP/hook.orig"
sed -i '' 's/\\bstate\\s\*\[:—-\]\\s\*\\\*\*\\s\*running\\b/\\bstate_NEVER_MATCHES\\b/' "$HOOK"
printf '{"transcript_path":"%s","session_id":"no-such-%s"}' "$TMP/a.jsonl" "$$" \
  | node "$HOOK" >/dev/null 2>&1; mec=$?
cp "$TMP/hook.orig" "$HOOK"
printf '{"transcript_path":"%s","session_id":"no-such-%s"}' "$TMP/a.jsonl" "$$" \
  | node "$HOOK" >/dev/null 2>&1; rec=$?
if [ "$mec" -eq 0 ] && [ "$rec" -eq 2 ]; then
  ok "MUTANT: blinding the claim detector stops the refusal, and restoring it brings it back"
else
  bad "mutant check inconclusive (mutant exit $mec, restored exit $rec) — the test may not be wired to the detector"
fi

echo
[ "$fails" -eq 0 ] && { echo "verify-state-claim: ALL PASS"; exit 0; } || { echo "verify-state-claim: $fails FAILED"; exit 1; }
