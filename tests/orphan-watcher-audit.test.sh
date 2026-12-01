#!/usr/bin/env bash
# Tests for hooks/orphan-watcher-audit.mjs.
#
# The audit can KILL a process, so the burden here is the opposite of a normal suite's: most of
# these assertions prove it does NOT kill something. The user's instruction on 2026-11-16 was "make
# sure the auditor doesn't accidentally terminate legitimate processes", and the live section below
# discharges it the only way that means anything -- a real process that the audit really evaluates,
# with ONE input changed per case, asserted to survive.
#
# The positive controls are the three real orphans of 2026-11-14 (a `gh-axi` poller 17 days old
# whose session read `done`) and the real counter-example from the same sweep (a `handoff.sh
# --watch` dispatcher whose armer was retired and whose subject was still working). If the kill
# case ever stops firing, or the dispatcher case ever starts firing, the audit has stopped working.
#
# No fault is ever armed in a tracked tree: every job store these tests read is a fresh mktemp
# directory passed to audit() as `home`, so no assertion depends on, or can disturb, the real job
# store in either configuration root.
set -uo pipefail
HOOK="$HOME/dotfiles/claude/hooks/orphan-watcher-audit.mjs"
TMP=$(mktemp -d)
PIDS=()
cleanup() {
  # Bound to scope exit, not to the success path: a failing assertion must not leave a loop armed.
  for p in ${PIDS+"${PIDS[@]}"}; do kill -9 "$p" 2>/dev/null; done
  rm -rf "$TMP"
}
trap cleanup EXIT
fails=0
ok() { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }

# ---- 1. the decision table, every branch, both directions ------------------------------------
node --input-type=module -e '
import { classify, TERMINAL_STATES } from "'"$HOOK"'"

const SPENDER = "export CODEX_COMPANION_SESSION_ID=X; until gh-axi run view 12345; do sleep 20; done"
const LOCAL   = "export CODEX_COMPANION_SESSION_ID=X; until [ -f /tmp/v.json ]; do sleep 20; done"
const WATCH   = "/bin/bash /x/handoff.sh --watch /x/H.md.dispatch --watch-gen 3"
const ANCIENT = 17 * 86400
const ONE     = ["11111111-2222-3333-4444-555555555555"]
const TWO     = ["11111111-2222-3333-4444-555555555555", "66666666-7777-8888-9999-aaaaaaaaaaaa"]

// A base case that SHOULD be killed, so every later case changes exactly one input from it.
const base = { proc: { pid: 1, ageSeconds: ANCIENT, command: SPENDER, isSelfOrAncestor: false },
               armer: { ids: ONE, state: "done" }, opts: {} }

const cases = [
  ["kill",   base, "THE 2026-11-14 ORPHAN: an ancient API poller whose armer reads done"],
  ["kill",   { ...base, armer: { ids: ONE, state: "failed" } }, "a failed armer is terminal too"],

  ["report", { ...base, proc: { ...base.proc, command: WATCH } },
             "THE COUNTER-EXAMPLE: a dispatcher is never killed, however old or dead its armer"],
  ["report", { ...base, armer: { ids: ONE, state: "blocked" } },
             "blocked is a LIVE session awaiting input, never a finished one"],
  ["report", { ...base, armer: { ids: ONE, state: "working" } }, "a working armer spares it"],
  ["report", { ...base, armer: { ids: ONE, state: "launching" } }, "a launching armer spares it"],
  ["report", { ...base, armer: { ids: ONE, state: "live-process" } },
             "a live process outranks a stale terminal record: a resumed seat is alive"],
  ["report", { ...base, armer: { ids: ONE, state: "unknown" } },
             "an unresolvable armer spares it: unknown is never dead"],
  ["report", { ...base, armer: { ids: ONE, state: "" } }, "an empty state spares it"],
  ["report", { ...base, armer: { ids: [], state: "done" } }, "no session id in argv spares it"],
  ["report", { ...base, armer: { ids: TWO, state: "done" } }, "two session ids spare it: no single armer"],
  ["report", { ...base, opts: { selfSessionId: ONE[0] } },
             "a loop armed by the session running the audit is spared"],
  ["report", { ...base, proc: { ...base.proc, command: SPENDER + " && gh pr merge 1 --auto" } },
             "a body that may MERGE when the wait ends is spared"],
  ["report", { ...base, proc: { ...base.proc, command: SPENDER + " && git push" } },
             "a body that may PUSH when the wait ends is spared"],
  ["report", { ...base, proc: { ...base.proc, command: LOCAL } },
             "a local-file poller costs nothing measurable, so it is only reported"],
  ["report", { ...base, proc: { ...base.proc, ageSeconds: null } },
             "an unreadable elapsed time spares it"],
  ["report", { ...base, proc: { ...base.proc, ageSeconds: 5 * 3600 } },
             "five hours is under the six-hour floor"],
  ["report", { ...base, opts: { killingEnabled: false } }, "a disarmed audit reports instead of killing"],

  ["ignore", { ...base, proc: { ...base.proc, command: "node /x/server.js" } }, "a non-loop is ignored"],
  ["ignore", { ...base, proc: { ...base.proc, isSelfOrAncestor: true } },
             "the audit never judges itself or an ancestor"],
]

let bad = 0
for (const [want, c, label] of cases) {
  const got = classify(c.proc, c.armer, c.opts)
  if (got.verdict !== want) { console.log(`  FAIL ${label}: wanted ${want}, got ${got.verdict} (${got.reason})`); bad++ }
  else console.log(`  ok   ${label}`)
}

// The boundary, asserted at both sides rather than on one convenient value.
const atFloor = classify({ ...base.proc, ageSeconds: 6 * 3600 }, base.armer, {})
const belowFloor = classify({ ...base.proc, ageSeconds: 6 * 3600 - 1 }, base.armer, {})
if (atFloor.verdict === "kill" && belowFloor.verdict === "report") console.log("  ok   the six-hour floor is exact at both sides")
else { console.log(`  FAIL the floor is not exact: at=${atFloor.verdict} below=${belowFloor.verdict}`); bad++ }

// The terminal set, pinned in BOTH directions, so widening it is a deliberate edit.
const want = ["done", "failed"]
const have = [...TERMINAL_STATES].sort()
if (JSON.stringify(have) === JSON.stringify(want)) console.log("  ok   exactly done and failed are terminal")
else { console.log(`  FAIL terminal states are ${JSON.stringify(have)}`); bad++ }

process.exit(bad === 0 ? 0 : 1)
' || fails=$((fails+1))

# ---- 2. the pure helpers ---------------------------------------------------------------------
node --input-type=module -e '
import { etimeSeconds, armerIdsIn, shapeOf, ancestorsOf, armerHasLiveProcess } from "'"$HOOK"'"
let bad = 0
const eq = (got, want, label) => {
  const a = JSON.stringify(got), b = JSON.stringify(want)
  if (a !== b) { console.log(`  FAIL ${label}: got ${a}, wanted ${b}`); bad++ } else console.log(`  ok   ${label}`)
}
eq(etimeSeconds("05:30"), 330, "elapsed MM:SS")
eq(etimeSeconds("07:05:30"), 25530, "elapsed HH:MM:SS")
eq(etimeSeconds("17-07:05:30"), 1494330, "elapsed DD-HH:MM:SS, the 17-day orphan")
eq(etimeSeconds("nonsense"), null, "an unparseable elapsed time is null, not zero")
eq(etimeSeconds(""), null, "an empty elapsed time is null")
eq(armerIdsIn("no ids here"), [], "no uuid")
eq(armerIdsIn("a 11111111-2222-3333-4444-555555555555 b"), ["11111111-2222-3333-4444-555555555555"], "one uuid")
eq(armerIdsIn("x 11111111-2222-3333-4444-555555555555 y 11111111-2222-3333-4444-555555555555"),
   ["11111111-2222-3333-4444-555555555555"], "the SAME uuid twice is one armer, not two")
eq(armerIdsIn("11111111-2222-3333-4444-555555555555 66666666-7777-8888-9999-aaaaaaaaaaaa").length, 2,
   "two distinct uuids")
eq(shapeOf("until x; do sleep 1; done"), "poll-loop", "a loop with a sleep is a poll loop")
eq(shapeOf("while :; do sleep 1; done"), "poll-loop", "while counts as well as until")
eq(shapeOf("until x; do echo y; done"), "not-a-watcher", "a loop with no sleep is not a wait loop")
eq(shapeOf("node x.js"), "not-a-watcher", "an ordinary process is not a wait loop")
eq(shapeOf("bash handoff.sh --watch /r --watch-gen 2"), "dispatcher", "a watch arm is a dispatcher")
// A dispatcher IS a sleep loop, so recognising it second would route it into the kill-eligible branch.
eq(shapeOf("bash handoff.sh --watch /r; until x; do sleep 5; done"), "dispatcher",
   "a dispatcher is recognised BEFORE the poll-loop shape, not after")
const ID = "11111111-2222-3333-4444-555555555555"
eq(armerHasLiveProcess(ID, [{ pid: 1, command: `claude --resume /p/${ID}.jsonl` }]), true,
   "a live resumed session vouches for its own uuid")
eq(armerHasLiveProcess(ID, [{ pid: 1, command: "claude --resume /p/other.jsonl" }]), false,
   "a process not carrying the uuid does not vouch")
// Two orphans armed by one dead session both carry its uuid; neither may answer for it.
eq(armerHasLiveProcess(ID, [{ pid: 1, command: `export X=${ID}; until gh pr view; do sleep 20; done` }]), false,
   "a WAIT LOOP carrying the uuid does not vouch for its own armer")
eq(armerHasLiveProcess(ID, [{ pid: 1, command: `handoff.sh --watch /r # ${ID}` }]), false,
   "a dispatcher carrying the uuid does not vouch either")
eq(armerHasLiveProcess(ID, [{ pid: 7, command: `claude --resume /p/${ID}.jsonl` }], new Set([7])), false,
   "an excluded pid (the ancestry of the audit itself) does not vouch")
const rows = [{ pid: 10, ppid: 5 }, { pid: 5, ppid: 1 }, { pid: 99, ppid: 1 }]
eq([...ancestorsOf(10, rows)].sort((a,b)=>a-b), [5, 10], "the ancestor chain stops at init")
eq([...ancestorsOf(99, rows)], [99], "a direct child of init is its own chain")
eq([...ancestorsOf(7, [{ pid: 7, ppid: 8 }, { pid: 8, ppid: 7 }])].sort((a,b)=>a-b), [7, 8],
   "a cycle in the process table terminates instead of hanging")
process.exit(bad === 0 ? 0 : 1)
' || fails=$((fails+1))

# ---- 3. the armer index, against a fabricated job store --------------------------------------
mkdir -p "$TMP/idx/.claude/jobs/aaa" "$TMP/idx/.claude1/jobs/bbb" "$TMP/idx/.claude/jobs/ccc" "$TMP/idx/.claude/jobs/ddd"
cat > "$TMP/idx/.claude/jobs/aaa/state.json" <<'J'
{"state":"done","sessionId":"aaaaaaaa-1111-2222-3333-444444444444"}
J
cat > "$TMP/idx/.claude1/jobs/bbb/state.json" <<'J'
{"state":"blocked","sessionId":"bbbbbbbb-1111-2222-3333-444444444444"}
J
cat > "$TMP/idx/.claude/jobs/ccc/state.json" <<'J'
{"state":"failed","resumeSessionId":"cccccccc-1111-2222-3333-444444444444",
 "linkScanPath":"/p/dddddddd-1111-2222-3333-444444444444.jsonl"}
J
printf 'this is not json' > "$TMP/idx/.claude/jobs/ddd/state.json"
node --input-type=module -e '
import { buildArmerIndex, jobRoots } from "'"$HOOK"'"
const roots = jobRoots("'"$TMP"'/idx")
let bad = 0
const eq = (got, want, label) => {
  if (got !== want) { console.log(`  FAIL ${label}: got ${JSON.stringify(got)}, wanted ${JSON.stringify(want)}`); bad++ }
  else console.log(`  ok   ${label}`)
}
eq(roots.length, 2, "BOTH configuration roots are read, not just the first")
const idx = buildArmerIndex(roots)
eq(idx.get("aaaaaaaa-1111-2222-3333-444444444444"), "done", "a sessionId resolves")
eq(idx.get("bbbbbbbb-1111-2222-3333-444444444444"), "blocked", "a record in the SECOND root resolves")
eq(idx.get("cccccccc-1111-2222-3333-444444444444"), "failed", "a resumeSessionId resolves")
eq(idx.get("dddddddd-1111-2222-3333-444444444444"), "failed", "a uuid embedded in the transcript path resolves")
eq(idx.get("eeeeeeee-1111-2222-3333-444444444444"), undefined, "an unknown uuid resolves to nothing")
eq(idx.size, 4, "an unreadable record is skipped rather than failing the whole index")
process.exit(bad === 0 ? 0 : 1)
' || fails=$((fails+1))

# ---- 4. live: a real loop whose armer cannot be resolved is NEVER killed ----------------------
# The control reproduces the probe's shape: a `;` chain the shell cannot exec away, so the session
# id stays in argv. `sh -c "VAR=x cmd"` would exec straight into cmd and lose it.
UNKNOWN_ID=$(uuidgen | tr 'A-Z' 'a-z')
mkdir -p "$TMP/live/.claude/jobs"
# >/dev/null is load-bearing, not tidiness: a background child INHERITS the suite's stdout, and
# while it holds that pipe open `bash suite.sh | tail` never finishes.
bash -c "export CODEX_COMPANION_SESSION_ID='$UNKNOWN_ID'; until curl -s -m 1 http://127.0.0.1:1/ ; do sleep 30; done" >/dev/null 2>&1 &
P_UNKNOWN=$!; PIDS+=("$P_UNKNOWN")
sleep 0.4
node --input-type=module -e '
import { audit } from "'"$HOOK"'"
const pid = Number("'"$P_UNKNOWN"'")
const r = audit({ home: "'"$TMP"'/live", kill: true })
const killed = r.killed.some((e) => e.pid === pid)
const reported = r.reported.find((e) => e.pid === pid)
if (killed) { console.log("  FAIL an unresolvable armer was KILLED"); process.exit(1) }
if (!reported) { console.log("  FAIL the live loop was not seen at all"); process.exit(1) }
console.log(`  ok   a real loop with an unresolvable armer is reported, not killed (${reported.reason})`)
' || fails=$((fails+1))
kill -0 "$P_UNKNOWN" 2>/dev/null && ok "the process is still alive after the audit" || bad "the process died"

# ---- 5. live POSITIVE CONTROL: the kill path must be able to fire -----------------------------
# A guard that can only ever fail is an absent guard, so this proves the kill works at all, using a
# fabricated job store and a zero floor so a fresh process is eligible.
DEAD_ID=$(uuidgen | tr 'A-Z' 'a-z')
mk_store() { # $1=store root  $2=state
  mkdir -p "$1/.claude/jobs/j1"
  printf '{"state":"%s","sessionId":"%s"}' "$2" "$DEAD_ID" > "$1/.claude/jobs/j1/state.json"
}
# Sets SPENDER_PID to a fresh API-polling loop carrying $DEAD_ID.
#
# It assigns a variable instead of echoing a pid, and the first version of this suite did echo one,
# which HUNG FOR EVER. `P=$(spawn_spender)` captures the subshell's stdout, the backgrounded loop
# inherits that pipe, and the command substitution cannot return until every writer closes it -- so
# the capture waits on a process designed never to exit. The same subshell also swallowed every
# `PIDS+=(...)`, leaving the cleanup trap unable to kill what it had spawned: two separate defects
# from one construct. Spawn in the caller's own shell, and redirect the child.
SPENDER_PID=""
spawn_spender() {
  bash -c "export CODEX_COMPANION_SESSION_ID='$DEAD_ID'; until curl -s -m 1 http://127.0.0.1:1/ ; do sleep 30; done" >/dev/null 2>&1 &
  SPENDER_PID=$!
  PIDS+=("$SPENDER_PID")
  sleep 0.4
}
# $1=store root  $2=kill-age hours  $3=pid
# Prints "killed <outcome>", or "spared <shape> <reason>", or "unseen".
#
# "unseen" is reported distinctly ON PURPOSE. A spared-versus-killed probe alone would pass for a
# process the audit never recognised at all, so every negative control below would go green if the
# shape matching silently broke. Naming the branch that fired is what makes each one a control.
run_audit() {
  ORPHAN_AUDIT_MIN_KILL_AGE_HOURS="${2:-0}" node --input-type=module -e '
import { audit } from "'"$HOOK"'"
const pid = Number(process.argv[1])
const r = audit({ home: process.argv[2], kill: true })
const k = r.killed.find((e) => e.pid === pid)
if (k) { console.log(`killed ${k.outcome}`); process.exit(0) }
const s = r.reported.find((e) => e.pid === pid)
console.log(s ? `spared ${s.shape} ${s.reason}` : "unseen")
' "$3" "$1"
}
mk_store "$TMP/pos" done
spawn_spender; P="$SPENDER_PID"
OUT=$(run_audit "$TMP/pos" 0 "$P")
case "$OUT" in
  killed*) ok "POSITIVE CONTROL: the 17-day-orphan shape IS killed when every condition holds ($OUT)" ;;
  *) bad "POSITIVE CONTROL did not fire: the kill path reported '$OUT'" ;;
esac
sleep 0.3
kill -0 "$P" 2>/dev/null && bad "the audit said it killed the process, but it is still alive" \
  || ok "the process is actually gone, not merely reported as killed"
if [ -s "$TMP/pos/.claude/ops/orphan-watcher-audit.log" ] \
   && grep -q "pid=$P" "$TMP/pos/.claude/ops/orphan-watcher-audit.log"; then
  ok "the kill is in the ledger, naming the pid"
else
  bad "no ledger line for pid $P"
fi

# ---- 6. live NEGATIVE CONTROLS: one input changed, process must survive -----------------------
# Each case is byte-identical to section 5 except for the single named difference.

mk_store "$TMP/neg-blocked" blocked
spawn_spender; P="$SPENDER_PID"
OUT=$(run_audit "$TMP/neg-blocked" 0 "$P")
case "$OUT" in
  'spared poll-loop its armer reads "blocked"'*) kill -0 "$P" 2>/dev/null \
     && ok "NEGATIVE CONTROL: a poll loop whose armer reads blocked is spared ON THAT GROUND" \
     || bad "the audit spared it and it died anyway" ;;
  *) bad "a live session's loop: wanted the blocked-armer branch, got '$OUT'" ;;
esac

mk_store "$TMP/neg-floor" done
spawn_spender; P="$SPENDER_PID"
OUT=$(run_audit "$TMP/neg-floor" 6 "$P")
case "$OUT" in
  *"under the 6h floor"*) kill -0 "$P" 2>/dev/null \
     && ok "NEGATIVE CONTROL: a fresh process is spared BY THE SIX-HOUR FLOOR, not by accident" \
     || bad "the audit spared it and it died anyway" ;;
  *) bad "the floor control: wanted the age branch, got '$OUT'" ;;
esac

mk_store "$TMP/neg-valve" done
mkdir -p "$TMP/neg-valve/.claude/ops"
touch "$TMP/neg-valve/.claude/ops/orphan-watcher-audit.off"
spawn_spender; P="$SPENDER_PID"
OUT=$(run_audit "$TMP/neg-valve" 0 "$P")
case "$OUT" in
  *"killing is disarmed"*) kill -0 "$P" 2>/dev/null \
     && ok "NEGATIVE CONTROL: the disarm file stops a kill that WOULD otherwise have fired" \
     || bad "the audit spared it and it died anyway" ;;
  *) bad "the disarm control: wanted the disarmed branch, got '$OUT'" ;;
esac

# The 2026-11-16 measurement, end to end: a terminal record beside a live process carrying the same
# uuid. Seven real sessions were in exactly this state, so the record alone would have called them
# dead. `sleep` stands in for the resumed `claude` process; what matters is that it is not a loop.
mk_store "$TMP/neg-resumed" done
spawn_spender; P="$SPENDER_PID"
bash -c "exec -a 'claude --resume /p/$DEAD_ID.jsonl' sleep 300" >/dev/null 2>&1 &
P_R=$!; PIDS+=("$P_R"); sleep 0.4
OUT=$(run_audit "$TMP/neg-resumed" 0 "$P")
case "$OUT" in
  *"live-process"*) kill -0 "$P" 2>/dev/null \
     && ok "NEGATIVE CONTROL: a live process OUTRANKS a stale terminal record" \
     || bad "the audit spared it and it died anyway" ;;
  *) bad "the resumed-session control: wanted the live-process branch, got '$OUT'" ;;
esac
kill -9 "$P_R" 2>/dev/null
# ...and with that process gone, the SAME shape is killed again, so the control above proves the
# probe rather than some unrelated reason for sparing it.
sleep 0.3
OUT=$(run_audit "$TMP/neg-resumed" 0 "$P")
case "$OUT" in
  killed*) ok "the same loop IS killed once no live process vouches for its armer" ;;
  *) bad "the probe's negative half did not restore the kill, got '$OUT'" ;;
esac

mk_store "$TMP/neg-watch" done
bash -c "export CODEX_COMPANION_SESSION_ID='$DEAD_ID'; exec -a 'handoff.sh --watch /x/r.dispatch' sleep 300" >/dev/null 2>&1 &
P_W=$!; PIDS+=("$P_W"); sleep 0.4
OUT=$(run_audit "$TMP/neg-watch" 0 "$P_W")
case "$OUT" in
  'spared dispatcher'*) kill -0 "$P_W" 2>/dev/null \
     && ok "NEGATIVE CONTROL: a dispatcher with a dead armer is spared AS A DISPATCHER" \
     || bad "the audit spared it and it died anyway" ;;
  *) bad "the dispatcher control: wanted the dispatcher branch, got '$OUT'" ;;
esac

# ---- 7. the hook as the session actually invokes it ------------------------------------------
# Without --kill it must never kill, whatever it finds, and it must never fail a session start.
spawn_spender; P="$SPENDER_PID"
printf '{"session_id":"%s"}' "$(uuidgen)" | node "$HOOK" >"$TMP/report.out" 2>&1; ec=$?
if [ "$ec" -eq 0 ]; then ok "the hook exits 0, so it cannot fail a session start"; else bad "the hook exited $ec"; fi
# PROOF THAT IT RAN AT ALL, not merely that it exited 0. A hook whose entry guard never fires
# exits 0 and kills nothing, which satisfies every other assertion in this section -- measured:
# this suite reported 66 passes while the hook was fully disabled by an unresolved import.
if grep -q 'Orphaned wait loops' "$TMP/report.out" && grep -q "pid $P" "$TMP/report.out"; then
  ok "the hook actually RAN: its report names the live loop"
else
  bad "the hook produced no report naming pid $P, so it may not have run at all: $(head -2 "$TMP/report.out")"
fi
kill -0 "$P" 2>/dev/null && ok "no --kill flag means nothing is killed" || bad "the report-only run killed something"
printf '{"session_id":"%s"}' "$(uuidgen)" | ORPHAN_AUDIT_MIN_KILL_AGE_HOURS=0 node "$HOOK" >/dev/null 2>&1
kill -0 "$P" 2>/dev/null && ok "a zero floor still kills nothing without --kill" || bad "the floor alone caused a kill"

printf '%s\n' "----"
if [ "$fails" -gt 0 ]; then printf '%s assertion group(s) failed\n' "$fails"; exit 1; fi
printf 'all assertions passed\n'
