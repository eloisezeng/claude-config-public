#!/bin/bash
# run-codex.sh — the watchdogged Codex launcher for codex-converge.
#
#   run-codex.sh --policy-version 2026-09-11-reachability-gate-v1 [--write] --arc DIR --track T --round N [--name NAME] \
#                <prompt-file> <out-file> <log-file> <workdir> [codex-args...]
#   run-codex.sh --policy-version 2026-09-11-reachability-gate-v1 [--write] --one-off <prompt-file> <out-file> <log-file> <workdir> [codex-args...]
#
# Every launch is ATTRIBUTED (arc → track → round) and runs through loop.py: it takes the
# worktree's read (or, with --write, exclusive) lock, refuses through the round gate until the
# previous round is closed and its TRIGGERED levers dispositioned, and quarantines a verdict
# whose tree moved while it was being read (rc 5).  --arc/--track/--round may also come from
# CC_ARC/CC_TRACK/CC_ROUND (arc defaults to $CLAUDE_JOB_DIR/tmp).  --one-off is the explicit
# opt-out for a single call outside any arc: unscheduled, unprofiled, no gate.  --scheduled is
# the inner marker loop.py passes back; callers never pass it.
#
#   run-codex.sh --policy-version 2026-09-11-reachability-gate-v1 prompt.txt "$ARC/$T-r$N.verdict.json" "$ARC/$T-r$N.run.log" "$WT" \
#     -p sol --output-schema "$HOME/dotfiles/claude/skills/codex-converge/review-output.schema.json"
#
# Supplies exactly one -s (never pass your own), plus -C <workdir>, -o <tmp> and stdin-piping;
# everything after <workdir> is passed through to `codex exec`.
#
#   default    -s read-only,      up to 3 attempts   (reviews)
#   --write    -s workspace-write, exactly 1 attempt (implementation)
#
# --write additionally REFUSES to start unless <workdir> is a linked git worktree (never the
# primary checkout), is not on main/master/develop, and is clean. It pins START_SHA and, on
# either outcome, prints the commits and changed files so the caller can check them against
# the task's allowlist. It never retries: a killed attempt may already have written or
# committed, so the worktree is quarantined for inspection instead.
#
# Guarantees:
#   - exit 0 ONLY if codex exited 0 AND wrote a non-empty regular file, which is then renamed
#     into place within the destination directory. A partial file is never promoted, and a
#     failed promotion leaves no partial destination behind.
#   - exit 8 if the tier the run ACTUALLY used cannot be established, or is not the one asked for:
#     no model/effort banner in the log, effort 'none' (a silent profile fall-through), or a banner
#     naming a different model/effort than an explicit -m / -c model_reasoning_effort requested.
#     The verdict is moved aside to <out-file>.void rather than returned as a completed review.
#   - <out-file> and <log-file> are locked for the run (an mkdir lock beside each), so two runs
#     cannot share a pair of paths and overwrite each other's evidence; they may not be equal.
#   - a run whose log goes idle for ~STALL_SECS is killed by process GROUP, escalated to
#     SIGKILL while any group member survives, and reaped under a deadline that the final
#     wait cannot exceed.
#   - non-retryable failures (bad schema, bad flag, unreadable schema file) report once.
#
# Exit codes: 0 verdict promoted | 1 attempts exhausted | 2 bad usage/environment
#             3 non-retryable request or usage error
#             4 --write run finished but left an uncommitted tree (transcript promoted, task failed)
#
# <out-file> and <log-file> should sit OUTSIDE the reviewed tree so review artifacts never
# pollute the diff under review.

set -u
set -m   # each background job becomes its own process-group leader, so we can kill the tree

WRITE_MODE=0
POLICY_VERSION="2026-09-11-reachability-gate-v1"
ACK_POLICY_VERSION=""
ARC=""; TRACK=""; ROUND=""; NAME=""; ONE_OFF=0; SCHEDULED=0
# Every long option takes BOTH `--flag value` and `--flag=value`.  The `=` form used to fall through
# to the `*) break` arm and become the <prompt-file> positional, which is the worst possible outcome:
# `--policy-version=<v>` left ACK_POLICY_VERSION empty and printed "convergence policy changed",
# sending the caller off to re-read SKILL.md over a shell-quoting difference, and `--arc=DIR` would
# have been opened as the prompt.  An unrecognised option must never silently become a positional.
# --- one lens per background job ------------------------------------------------------------------
# Parallel lenses are the policy; three lenses sharing ONE reapable job is not, and the difference is
# invisible at the moment of launch. Measured 2026-09-07 (arc 8109eefe): three review lenses were
# launched from one background Bash job, the harness's low-memory guard killed that job, the SIGTERM
# reached every codex child it had started, and a single reap cost the whole round.
#
# The unit is the job SHELL, not the process group. loop.py starts its child in a NEW process group
# (verified live: three sibling run-codex.sh processes each led their own group), so a pgid
# comparison sees three siblings as three jobs and this guard would never fire. The job shell is the
# last ancestor below the first `claude` ancestor -- one Bash tool call, one shell, one reap.
# `--track` is read from a sibling run-codex.sh OR loop.py, because the SCHEDULED inner launcher
# carries no --track on its own command line; its loop.py parent does. `claude` is matched on ucomm
# as a separate ps field, never inside the command line, where every /Users/*/.claude/... path is a
# false positive.
#
# Where no job shell can be identified (a plain terminal, CI) the guard ABSTAINS and says so on
# stderr: an abstention that announces itself is not a silent pass. RUN_CODEX_JOB_PID names the job
# explicitly, which is also how the test suite reaches the rule.
_refuse_multitrack_job() {
  [ -n "$TRACK" ] || return 0
  _sib="$(ps -Ao pid=,ppid=,ucomm=,command= 2>/dev/null | awk -v me="$$" -v mytrack="$TRACK" -v forced="${RUN_CODEX_JOB_PID:-}" '
    { pid = $1; ppid[pid] = $2; ucomm[pid] = $3; cmd[pid] = $0 }
    END {
      if (forced != "") { job = forced }
      else {
        p = me; prev = ""
        while (p != "" && p != "1" && p != "0" && (p in ppid)) {
          if (ucomm[p] ~ /claude/) { job = prev; break }
          prev = p; p = ppid[p]
        }
      }
      if (job == "" || !(job in ppid)) { print "ABSTAIN"; exit }
      # The ancestors of this launch are not sibling lenses: the shell that
      # started it carries "run-codex.sh --track ..." in its command text, and
      # when that text names the track through a shell variable the literal
      # token differs from the expanded one, so the guard refused every launch
      # written that way as a second lens in its own job. (No apostrophes in
      # this comment: the awk program is single-quoted.)
      a = ppid[me]
      while (a != "" && a != "1" && a != "0" && (a in ppid)) { anc[a] = 1; a = ppid[a] }
      for (q in cmd) {
        if (q == me || (q in anc)) continue
        if (cmd[q] !~ /run-codex\.sh/ && cmd[q] !~ /loop\.py/) continue
        n = split(cmd[q], f, /[ \t]+/); t = ""
        for (i = 1; i <= n; i++) {
          if (f[i] == "--track" && i < n) { t = f[i + 1]; break }
          if (f[i] ~ /^--track=/) { t = substr(f[i], 9); break }
        }
        if (t == "" || t == mytrack) continue
        a = q; hit = 0
        while (a != "" && a != "1" && a != "0" && (a in ppid)) {
          if (a == job) { hit = 1; break }
          a = ppid[a]
        }
        if (hit) { print q " " t; exit }
      }
    }')"
  case "$_sib" in
    ABSTAIN)
      echo "run-codex: one-lens-per-job guard ABSTAINED -- no job shell in this process's ancestry." >&2
      echo "run-codex: export RUN_CODEX_JOB_PID=<pid whose death would take this run with it> to enable it." >&2
      return 0 ;;
    "") return 0 ;;
  esac
  _sib_pid="${_sib%% *}"; _sib_track="${_sib#* }"
  echo "run-codex: this background job is ALREADY running track '$_sib_track' (pid $_sib_pid); this launch is track '$TRACK'." >&2
  echo "run-codex: one reap kills a whole job. Three lenses in one job is how a single low-memory kill" >&2
  echo "run-codex: cost an entire review round on 2026-09-07 -- 850 KB of reasoning, zero verdicts." >&2
  echo "run-codex: launch each lens in its OWN background job. The lenses stay parallel; they just" >&2
  echo "run-codex: stop sharing one fate." >&2
  exit 2
}

while [ "$#" -gt 0 ]; do
  _opt="$1"; _val=""; _has_val=0
  case "$_opt" in
    --*=*) _val="${_opt#*=}"; _opt="${_opt%%=*}"; _has_val=1 ;;
  esac
  # For the space form, consume the next argv element as the value.
  _take() {
    if [ "$_has_val" -eq 1 ]; then printf '%s' "$_val"; return 0; fi
    [ "$#" -ge 2 ] || return 1
    printf '%s' "$2"
  }
  case "$_opt" in
    --write) WRITE_MODE=1; shift ;;
    --arc|--track|--round|--name)
      _v="$(_take "$@")" || { echo "run-codex: $_opt requires a value" >&2; exit 2; }
      case "$_opt" in
        --arc) ARC="$_v" ;; --track) TRACK="$_v" ;; --round) ROUND="$_v" ;; --name) NAME="$_v" ;;
      esac
      if [ "$_has_val" -eq 1 ]; then shift; else shift 2; fi ;;
    --one-off) ONE_OFF=1; shift ;;
    --scheduled)
      echo "run-codex: --scheduled is not a caller option. The inner handshake is CC_LOOP_JOB/CC_LOOP_ARC, set by loop.py and verified against its ledger." >&2
      exit 2 ;;
    --policy-version)
      _v="$(_take "$@")" || { echo "run-codex: --policy-version requires a value" >&2; exit 2; }
      ACK_POLICY_VERSION="$_v"
      if [ "$_has_val" -eq 1 ]; then shift; else shift 2; fi ;;
    --*)
      echo "run-codex: unrecognised option '$1' before <prompt-file>." >&2
      echo "run-codex: launcher options are --policy-version, --write, --arc, --track, --round, --name, --one-off;" >&2
      echo "run-codex: codex's own flags go AFTER <workdir>." >&2
      exit 2 ;;
    *) break ;;
  esac
done

if [ "$ACK_POLICY_VERSION" != "$POLICY_VERSION" ]; then
  echo "run-codex: convergence policy changed; refusing a stale-session launch." >&2
  echo "run-codex: re-read ~/dotfiles/claude/skills/codex-converge/SKILL.md in full." >&2
  echo "run-codex: then retry with --policy-version $POLICY_VERSION" >&2
  exit 2
fi

if [ "$#" -lt 4 ]; then
  echo "usage: run-codex.sh --policy-version $POLICY_VERSION [--write] (--arc DIR --track T --round N [--name NAME] | --one-off) <prompt-file> <out-file> <log-file> <workdir> [codex-args...]" >&2
  exit 2
fi
PROMPT="$1"; OUT="$2"; LOG="$3"; WORKDIR="$4"
shift 4

# ---- scheduler handshake ----------------------------------------------------------------
# An unattributed launch is invisible to `loop.py profile` (lever L7), can fight a scheduled
# job for the machine, and skips the round gate — so it is refused, not tolerated.  The
# attributed launch re-executes THIS script through loop.py, which hands the inner run a
# ledger-verified CC_LOOP_JOB handshake; the inner run
# below is byte-for-byte the launcher it always was.
HERE="$(cd "$(dirname "$0")" && pwd)"
SELF="$HERE/$(basename "$0")"
# Inner handshake. loop.py exports CC_LOOP_JOB/CC_LOOP_ARC to the child it launches and has
# already appended that job's `start` event, carrying its own pid, to the arc ledger. We honour
# the marker only when the ledger shows THIS job started by OUR parent process — a caller who
# merely sets the variables (or passes a flag) cannot skip scheduling.
if [ -n "${CC_LOOP_JOB:-}" ] || [ -n "${CC_LOOP_ARC:-}" ]; then
  if [ -n "${CC_LOOP_JOB:-}" ] && [ -n "${CC_LOOP_ARC:-}" ] && [ -f "$CC_LOOP_ARC/jobs.jsonl" ] \
     && grep -q -- "\"ev\": \"start\".*\"job\": \"$CC_LOOP_JOB\".*\"pid\": $PPID[,}]" "$CC_LOOP_ARC/jobs.jsonl" 2>/dev/null; then
    SCHEDULED=1
  else
    echo "run-codex: CC_LOOP_JOB='${CC_LOOP_JOB:-}' is set but ${CC_LOOP_ARC:-<unset>}/jobs.jsonl has no start event for it from parent pid $PPID — refusing the unverified inner handshake" >&2
    exit 2
  fi
fi
# `--one-off` means "not attributed to a convergence arc". It never meant "unsynchronized".
# Measured round 3 (CORR1): the old guard was `[ "$SCHEDULED" -eq 0 ] && [ "$ONE_OFF" -eq 0 ]`, so
# --one-off skipped loop.py altogether -- and with it the tree lock and the before/after movement
# check. A one-off review of a worktree a scheduled --write was editing returned 0 and promoted an
# approving verdict over a hybrid snapshot, and `--write --one-off` let two Codex writers enter one
# clean linked worktree at once. The tree lock is keyed on the worktree TOPLEVEL (see
# loop.py:tree_lock_name), never on the arc, so scheduling a one-off into a throwaway arc takes the
# SAME lock every scheduled job takes.
if [ "$ONE_OFF" -eq 1 ] && [ "$WRITE_MODE" -eq 1 ]; then
  echo "run-codex: --write --one-off is refused: a one-off writer would take no exclusive tree lock, so two of them can enter one worktree at once." >&2
  echo "run-codex: attribute the write to an arc instead (--arc DIR --track T --round N) so it is scheduled, locked and ledgered." >&2
  exit 2
fi
if [ "$SCHEDULED" -eq 0 ]; then
  if [ "$ONE_OFF" -eq 1 ]; then
    # Outside a git tree there is no toplevel to lock and no movement to prove, so a one-off stays
    # unscheduled. Inside one it is scheduled into a per-user throwaway arc: nobody wants round
    # accounting for a one-off, but everybody wants its shared tree lock and its movement check.
    # The reserved track `one-off` at round 1, always: rounds start at 1 (loop.py refuses 0 --
    # measured, the first version of this fix used 0 and every one-off was gate-refused), and the
    # launch gate looks for the highest EARLIER round with activity on the track. There is never a
    # round before 1, and nothing ever closes a round on this track, so a one-off can neither be
    # blocked by nor block a real arc -- while still queueing on the same worktree lock as one.
    if git -C "$WORKDIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      ARC="${CC_ONEOFF_ARC:-${TMPDIR:-/tmp}/cc-one-off-$(id -u)}"
      # The reserved track name is READ from loop.py rather than spelled here: loop.py exempts
      # exactly this track from its review-name-collision rule, and a second spelling of a
      # reserved name is how that exemption comes to cover a track this launcher no longer uses.
      TRACK="$(python3 "$HERE/loop.py" one-off-track)" || TRACK=""
      [ -n "$TRACK" ] || { echo "run-codex: cannot read the reserved one-off track name from $HERE/loop.py — refusing rather than guessing it." >&2; exit 2; }
      ROUND=1
      mkdir -p "$ARC" || { echo "run-codex: cannot create the one-off arc directory $ARC" >&2; exit 2; }
    fi
  else
    [ -n "$ARC" ] || ARC="${CC_ARC:-}"
    if [ -z "$ARC" ] && [ -n "${CLAUDE_JOB_DIR:-}" ]; then ARC="$CLAUDE_JOB_DIR/tmp"; fi
    [ -n "$TRACK" ] || TRACK="${CC_TRACK:-}"
    [ -n "$ROUND" ] || ROUND="${CC_ROUND:-}"
    if [ -z "$ARC" ] || [ -z "$TRACK" ] || [ -z "$ROUND" ]; then
      echo "run-codex: this launch is not attributed to an arc/track/round, so it would be unscheduled and unprofiled." >&2
      echo "run-codex: pass --arc DIR --track T --round N (or export CC_ARC/CC_TRACK/CC_ROUND; arc defaults to \$CLAUDE_JOB_DIR/tmp)," >&2
      echo "run-codex: or --one-off for a single call outside any convergence arc." >&2
      exit 2
    fi
  fi
  if [ -n "$ARC" ]; then
    case "$ROUND" in ''|*[!0-9]*) echo "run-codex: --round must be a whole number, got '$ROUND'" >&2; exit 2 ;; esac
    # Only the OUTER launcher reaches here with a --track; the scheduled inner one has TRACK empty
    # and the guard returns immediately, so a run is never refused because of its own loop.py parent.
    _refuse_multitrack_job
    [ -x "$HERE/loop.py" ] || [ -f "$HERE/loop.py" ] || { echo "run-codex: $HERE/loop.py is missing — cannot schedule" >&2; exit 2; }
    # loop.py runs the inner launcher with cwd=<workdir>, so every path must be absolute before the
    # re-exec or a relative prompt/out/log resolves somewhere else inside the child.
    _abs() { case "$1" in /*) printf '%s\n' "$1" ;; *) printf '%s/%s\n' "$PWD" "$1" ;; esac; }
    PROMPT="$(_abs "$PROMPT")"; OUT="$(_abs "$OUT")"; LOG="$(_abs "$LOG")"; WORKDIR="$(_abs "$WORKDIR")"
    KIND=review; WFLAG=""
    if [ "$WRITE_MODE" -eq 1 ]; then KIND=write; WFLAG="--write"; fi
    if [ -z "$NAME" ]; then NAME="$(basename "$OUT")"; NAME="${NAME%.verdict.json}"; NAME="${NAME%.json}"; fi
    # A workdir that is not a git tree gets no tree lock (nothing can prove it unchanged), but is
    # still scheduled and ledgered; loop.py refuses --tree on a non-repo, so only pass it when true.
    TREEFLAG=""
    git -C "$WORKDIR" rev-parse --is-inside-work-tree >/dev/null 2>&1 && TREEFLAG=1
    # $WFLAG is unquoted on purpose: empty must vanish, and it is never anything but "--write".
    # shellcheck disable=SC2086
    exec python3 "$HERE/loop.py" run --arc "$ARC" --track "$TRACK" --round "$ROUND" --kind "$KIND" \
      --name "$NAME" ${TREEFLAG:+--tree "$WORKDIR"} --out "$OUT" --log "$LOG" --no-capture \
      -- "$SELF" --policy-version "$POLICY_VERSION" $WFLAG "$PROMPT" "$OUT" "$LOG" "$WORKDIR" "$@"
  fi
fi

# Review runs are read-only and retryable. Mutating runs are neither: a killed attempt may
# already have written or committed, so a retry would inherit partial state and silently
# duplicate work. One attempt, then quarantine for inspection.
if [ "$WRITE_MODE" -eq 1 ]; then
  SANDBOX="workspace-write"
  ATTEMPTS=1
  # An implementation run reasons in long silent stretches -- the model composes a whole file, or
  # thinks through a decision table, with no tool call and so no log line. Measured 2026-09-02: a
  # solx --write slice was killed at 150s idle mid-work, having written nothing, and the kill cost
  # the entire run because a mutating run is never retried. Read-only reviews emit tool traffic far
  # more steadily, so only the write path needs the wider window.
  DEFAULT_STALL_LIMIT=60   # ~600s of silence
else
  SANDBOX="read-only"
  ATTEMPTS=3
  DEFAULT_STALL_LIMIT=15   # ~150s of silence
fi

# POLL and IDLE_WINDOW are overridable for ONE reason: at their real values a test that wants to
# see the watchdog actually fire has to sit through 150s of silence, so no test ever did, and
# `find ... -newermt` could be broken to `false` -- classifying every long run as idle and killing
# it -- with the whole suite still green. They are read from the environment, validated as positive
# whole numbers (an empty or non-numeric override would make `sleep` and `find` fail every poll,
# which reads as a stall and kills a healthy run), and echoed into the log so a run always records
# the window it was actually judged against.
# It refuses with `return`, never `exit`: the function runs inside `$( )`, so an `exit` there ends
# only the SUBSHELL. The message still reaches stderr -- which is what hid this for so long -- but
# the caller's variable is left EMPTY, `set -e` is not in force here, and the run proceeds to poll
# with a broken window and exits 0. A refusal that refuses nothing is worse than no check at all,
# so the non-zero status has to travel back through the assignment: every call site is
# `VAR="$(_posint ...)" || exit 2`, and a new knob added here must carry that suffix too.
_posint() {   # $1 = value, $2 = variable name; echoes the value, or RETURNS non-zero to refuse
  case "$1" in ''|*[!0-9]*|0*[!0-9]*) echo "run-codex: $2 must be a positive whole number, got '$1'" >&2; return 2 ;; esac
  [ "$1" -gt 0 ] || { echo "run-codex: $2 must be greater than 0, got '$1'" >&2; return 2; }
  printf '%s' "$1"
}
POLL="$(_posint "${RUN_CODEX_POLL:-10}" RUN_CODEX_POLL)" || exit 2                 # seconds between liveness checks
IDLE_WINDOW="$(_posint "${RUN_CODEX_IDLE_WINDOW:-25}" RUN_CODEX_IDLE_WINDOW)" || exit 2   # log counts as idle if untouched this long
# STALL_LIMIT was read straight from the environment while the comment above claimed all three were
# validated. It is the multiplier in `POLL * STALL_LIMIT`, so a non-numeric override made every
# `[ "$STALE" -ge "$STALL_LIMIT" ]` a shell error and the watchdog never fired at all.
STALL_LIMIT="$(_posint "${RUN_CODEX_STALL_LIMIT:-$DEFAULT_STALL_LIMIT}" RUN_CODEX_STALL_LIMIT)" || exit 2  # consecutive idle windows before we kill (~150s read-only, ~600s --write; override via env for runs with long silent final composition)
REAP_LIMIT=15     # seconds to wait at each escalation step before giving up

# Wait up to $1 seconds for the next liveness check, returning the moment the child is gone.
# This was a bare `sleep "$POLL"`, which slept the WHOLE interval even when codex had already
# exited milliseconds in -- so every run paid a full poll of dead time at the end, and every
# RETRY paid it again. Measured 2026-09-04: tests/codex-loop.test.sh takes 841s, of which ~300s
# is this sleep across ~33 launcher invocations whose stub exits instantly (23 gaps of 10-11s =
# one poll each, 10 gaps of 29-32s = a three-attempt run) -- more than the 143s 94-mutant
# battery, and the reason the suite sat at 7% under the 900s run-all ceiling.
# The watchdog's JUDGEMENT is unchanged: the idle/stall accounting below still runs once per
# COMPLETED poll of a living child, and returning early only hands that accounting a fresher
# log than it would otherwise have read.
poll_wait() {
  _left="$1"
  while [ "$_left" -gt 0 ]; do
    kill -0 "$C_PID" 2>/dev/null || return 0
    sleep 1
    _left=$((_left - 1))
  done
}

[ -f "$PROMPT" ] || { echo "run-codex: prompt file not found: $PROMPT" >&2; exit 2; }
[ -d "$WORKDIR" ] || { echo "run-codex: workdir not found: $WORKDIR" >&2; exit 2; }
[ -d "$OUT" ] && { echo "run-codex: <out-file> is a directory: $OUT" >&2; exit 2; }
[ -d "$LOG" ] && { echo "run-codex: <log-file> is a directory: $LOG" >&2; exit 2; }
OUT_DIR="$(dirname "$OUT")"
for d in "$OUT_DIR" "$(dirname "$LOG")"; do
  [ -d "$d" ] && [ -w "$d" ] || { echo "run-codex: not a writable directory: $d" >&2; exit 2; }
done

# --- one run per artifact path -----------------------------------------------------------------
# `: > "$LOG"` truncates, and the verdict is renamed over <out-file>. Two runs aimed at one pair of
# paths therefore destroy each other's evidence: the second truncates the first's log mid-run (which
# the watchdog reads as freshness, and the tier check then reads as an absent banner), and whichever
# finishes last silently overwrites the other's verdict -- so a caller reads a verdict about a range
# it never asked about. SKILL.md's own examples used the fixed /tmp/cc-verdict.json and /tmp/cc-run.log
# for years, which makes two concurrent one-offs the DEFAULT, not the exotic case.
#
# A lock, not a warning: an mkdir on the path itself, which is atomic on every filesystem this runs on
# (no flock(1) on macOS). A holder that died leaves its directory behind, so the pid inside is checked
# and a dead holder's lock is taken over once -- a wedged path that can never be reused is a worse
# failure than the collision.
_norm() {   # resolve the DIRECTORY physically; the basename may not exist yet
  printf '%s/%s\n' "$(cd "$(dirname "$1")" && pwd -P)" "$(basename "$1")"
}
if [ "$(_norm "$OUT")" = "$(_norm "$LOG")" ]; then
  echo "run-codex: <out-file> and <log-file> are the same path ($OUT)." >&2
  echo "run-codex: the log redirect would truncate the verdict and the verdict would overwrite the log." >&2
  exit 2
fi
ARTIFACT_LOCKS=""
_release_artifact_locks() {
  for _d in $ARTIFACT_LOCKS; do rm -f "$_d/pid" 2>/dev/null; rmdir "$_d" 2>/dev/null; done
  ARTIFACT_LOCKS=""
}
trap _release_artifact_locks EXIT
for _p in "$OUT" "$LOG"; do
  _l="$_p.runlock"
  if ! mkdir "$_l" 2>/dev/null; then
    _holder="$(cat "$_l/pid" 2>/dev/null || true)"
    if [ -n "$_holder" ] && kill -0 "$_holder" 2>/dev/null; then
      echo "run-codex: $_p is already in use by run-codex pid $_holder." >&2
      echo "run-codex: give this run its own <out-file>/<log-file> (they must be unique per run)." >&2
      exit 2
    fi
    # No live holder: a crashed run left the directory. Take it over, once.
    rm -f "$_l/pid" 2>/dev/null
    rmdir "$_l" 2>/dev/null
    if ! mkdir "$_l" 2>/dev/null; then
      echo "run-codex: cannot lock $_p (stale lock $_l could not be reclaimed)." >&2
      exit 2
    fi
  fi
  printf '%s\n' "$$" > "$_l/pid" 2>/dev/null || true
  ARTIFACT_LOCKS="$ARTIFACT_LOCKS $_l"
done

# --- Codex profile preflight ------------------------------------------------
# `codex exec -p <name>` with no matching profile is NOT an error: it silently falls through
# to the base config. Measured on this Mac 2026-08-17: `-p terrax` (absent here) ran
# gpt-5.6-sol at reasoning effort "none" while the caller believed it had asked for
# Terra/xhigh. Profiles and tier availability are PER-MACHINE, so a skill shared between
# machines cannot assume a profile exists. Refuse up front rather than review at a silently
# downgraded tier.
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
REQ_PROFILE=""
REQ_MODEL=""
REQ_EFFORT=""
_want_profile=0
_want_model=0
_want_config=0
for _a in "$@"; do
  if [ "$_want_profile" -eq 1 ]; then REQ_PROFILE="$_a"; _want_profile=0; continue; fi
  if [ "$_want_model" -eq 1 ]; then REQ_MODEL="$_a"; _want_model=0; continue; fi
  if [ "$_want_config" -eq 1 ]; then
    case "$_a" in model_reasoning_effort=*) REQ_EFFORT="${_a#model_reasoning_effort=}" ;; esac
    _want_config=0; continue
  fi
  case "$_a" in
    -p|--profile) _want_profile=1 ;;
    --profile=*)  REQ_PROFILE="${_a#--profile=}" ;;
    -m|--model)   _want_model=1 ;;
    --model=*)    REQ_MODEL="${_a#--model=}" ;;
    -c|--config)  _want_config=1 ;;
    --config=model_reasoning_effort=*) REQ_EFFORT="${_a#--config=model_reasoning_effort=}" ;;
    # The tier check below reads codex's own plain-text banner out of the log. `--json` replaces
    # that banner with JSONL, so every read comes back empty, every run reports the tier as
    # "unknown", and the one check standing between a silent profile fall-through and a promoted
    # verdict abstains on every single run. This skill never needs it (the output contract is
    # `--output-schema`, which is unaffected), so it is refused rather than silently unverified.
    --json|--experimental-json)
      echo "run-codex: $_a is refused: it replaces codex's plain banner with JSONL, and the tier" >&2
      echo "run-codex: check reads that banner -- every run would promote a verdict from an" >&2
      echo "run-codex: unverified tier. Use --output-schema for a structured verdict instead." >&2
      exit 2 ;;
  esac
done
# Quotes are stripped so `-c model_reasoning_effort="xhigh"` compares equal to the banner's `xhigh`
# (the shell removes them for an unquoted value, but not from `--config=...="xhigh"` written literally).
REQ_EFFORT="${REQ_EFFORT%\"}"; REQ_EFFORT="${REQ_EFFORT#\"}"
REQ_EFFORT="${REQ_EFFORT%\'}"; REQ_EFFORT="${REQ_EFFORT#\'}"
if [ "$_want_profile" -eq 1 ]; then
  echo "run-codex: -p/--profile given with no profile name" >&2; exit 2
fi
if [ -n "$REQ_PROFILE" ]; then
  # The name is data, not a pattern. It used to be interpolated straight into a grep -E regex, so
  # a name carrying a metacharacter matched a profile it does not name -- `-p '.*'` matches
  # `[profiles.sol]` and the guard waves it through, after which codex silently falls back to the
  # base config and the verdict comes from a tier nobody chose. That is the exact failure this
  # guard exists to catch, so the comparison is literal and the name itself is constrained.
  case "$REQ_PROFILE" in
    *[!A-Za-z0-9._-]*|''|.|..|*..*)
      echo "run-codex: profile name '$REQ_PROFILE' is not a plain profile name" >&2
      echo "run-codex: (letters, digits, dot, underscore, dash; no path segments)" >&2
      exit 2 ;;
  esac
  _found=0
  if [ -f "$CODEX_HOME/$REQ_PROFILE.config.toml" ]; then _found=1; fi
  if [ "$_found" -eq 0 ] && [ -f "$CODEX_HOME/config.toml" ]; then
    while IFS= read -r _p; do
      if [ -n "$_p" ] && [ "$_p" = "$REQ_PROFILE" ]; then _found=1; fi
    done <<EOF
$(grep -oE '^\[profiles\.[^]]+\]' "$CODEX_HOME/config.toml" 2>/dev/null | sed 's|^\[profiles\.||; s|\]$||; s|"||g')
EOF
  fi
  if [ "$_found" -eq 0 ]; then
    {
      echo "run-codex: codex profile '$REQ_PROFILE' does not exist in $CODEX_HOME."
      echo "run-codex: codex would SILENTLY fall back to the base config rather than error,"
      echo "run-codex: so this run would report a verdict from a tier you did not choose."
      echo "run-codex: profiles installed on THIS machine:"
      ls -1 "$CODEX_HOME"/*.config.toml 2>/dev/null \
        | sed 's|.*/||; s|\.config\.toml$||; s|^|  - |' || true
      grep -oE '^\[profiles\.[^]]+\]' "$CODEX_HOME/config.toml" 2>/dev/null \
        | sed 's|^\[profiles\.||; s|\]$||; s|"||g; s|^|  - |' || true
    } >&2
    exit 2
  fi
fi

# The stall detector is only meaningful if the freshness probe actually works. Prove it here,
# so a `find` without -newermt cannot silently masquerade as "the log is idle" and kill
# healthy runs.
PROBE="$(mktemp "${TMPDIR:-/tmp}/run-codex-probe.XXXXXX")" || { echo "run-codex: mktemp failed" >&2; exit 2; }
if [ -z "$(find "$PROBE" -newermt '-60 seconds' 2>/dev/null)" ]; then
  rm -f "$PROBE"
  echo "run-codex: this find(1) does not support -newermt; the stall detector would kill healthy runs" >&2
  exit 2
fi
rm -f "$PROBE"

# Mutating runs must be bounded BEFORE anything is written: a real linked worktree (never the
# primary checkout), never on a default branch, and clean — so START_SHA...HEAD afterwards is
# exactly what this run did and nothing else.
START_SHA=""
if [ "$WRITE_MODE" -eq 1 ]; then
  # Both paths must be resolved the SAME way (physical, symlinks followed): --absolute-git-dir
  # can return /tmp/... while `cd && pwd` returns /private/tmp/..., which made them never
  # compare equal and silently disabled the primary-checkout guard.
  git -C "$WORKDIR" rev-parse --git-dir >/dev/null 2>&1 || {
    echo "run-codex: --write requires a git worktree: $WORKDIR" >&2; exit 2; }
  GIT_DIR_P="$(cd "$WORKDIR" && cd "$(git rev-parse --git-dir 2>/dev/null)" && pwd)" || GIT_DIR_P=""
  # --git-common-dir prints RELATIVE to the workdir, so it must be resolved from there; doing
  # it from the caller's cwd silently produced a non-matching path and disabled this guard.
  COMMON_P="$(cd "$WORKDIR" && cd "$(git rev-parse --git-common-dir 2>/dev/null)" && pwd)" || COMMON_P=""
  if [ -z "$COMMON_P" ] || [ "$GIT_DIR_P" = "$COMMON_P" ]; then
    echo "run-codex: --write refuses the PRIMARY checkout; use a linked worktree ($WORKDIR)" >&2
    exit 2
  fi
  BRANCH_P="$(git -C "$WORKDIR" rev-parse --abbrev-ref HEAD 2>/dev/null)"
  case "$BRANCH_P" in
    main|master|develop)
      echo "run-codex: --write refuses default branch '$BRANCH_P'; branch first" >&2; exit 2 ;;
    HEAD)
      # Commits made on a detached HEAD are unreachable from any branch and trivially lost.
      echo "run-codex: --write refuses a detached HEAD; check out a branch first" >&2; exit 2 ;;
  esac
  if [ -n "$(git -C "$WORKDIR" status --porcelain 2>/dev/null)" ]; then
    echo "run-codex: --write requires a clean worktree; commit or stash first" >&2; exit 2
  fi
  START_SHA="$(git -C "$WORKDIR" rev-parse HEAD)"
  echo "run-codex: write mode on branch '$BRANCH_P', START_SHA=$START_SHA" >&2
  # A linked worktree's git metadata lives under the PRIMARY repo's .git (COMMON_P), OUTSIDE the
  # workspace-write sandbox — without this grant `git commit` fails with EPERM and every write
  # task ends rc=4 with its work stranded uncommitted (verified 2026-08-07, round-9 task C1; the
  # grant verified working on tasks C2/C3, which committed themselves). Prepended so a caller's
  # own writable_roots -c, passed later on the command line, still wins if supplied.
  set -- -c "sandbox_workspace_write.writable_roots=[\"$COMMON_P\"]" "$@"
  # Commits carry Codex authorship by default so the authorship ledger matches the git log.
  export GIT_AUTHOR_NAME="Codex GPT-5.6 Sol"
  export GIT_AUTHOR_EMAIL="codex@openai.com"
fi

# Never let a stale verdict from an earlier round survive a failed one: a caller that reads
# $OUT after a non-zero exit would consume the previous round's answer as if it were this one's.
rm -f "$OUT" || { echo "run-codex: cannot remove existing output file: $OUT" >&2; exit 2; }
[ -e "$OUT" ] && { echo "run-codex: output path still exists after removal: $OUT" >&2; exit 2; }
# The salvage sidecars below are per-RUN evidence, and stale evidence is worse than none: a successor
# that reads a previous run's salvage as if it described this one is adjudicating a dead lead.
rm -f "$OUT.salvage.txt" "$OUT.partial.json" 2>/dev/null || true
rm -f "$LOG".attempt* 2>/dev/null || true

# --- machine preflight ----------------------------------------------------------------------------
# Measured 2026-09-07, at the reap that cost round 1: the machine was at 52% free memory with 158
# claude processes alive. Free memory is therefore NOT the signal -- a threshold on it would have
# read green at the exact moment of the kill. It is RECORDED here for the postmortem and deliberately
# not gated on, and saying which of the two readings is the gate is the point: a number printed
# beside a refusal reads like the reason for it.
#
# What IS gated is the count of `codex exec` processes already running on this machine -- the one
# quantity this launcher can see itself adding to. Above the cap the run QUEUES rather than refusing:
# an unattended arc that waits ten minutes has lost ten minutes, one that refuses has lost the round,
# and losing the round is the failure this whole section exists to stop repeating.
CODEX_CAP="$(_posint "${RUN_CODEX_MAX_CODEX_PROCS:-12}" RUN_CODEX_MAX_CODEX_PROCS)" || exit 2
# Zero is a legitimate value here and _posint refuses it, so this one is checked separately:
# RUN_CODEX_QUEUE_WAIT=0 means "refuse immediately instead of queueing", which is how the test
# suite reaches the refusal without waiting a quarter of an hour for it.
QUEUE_WAIT="${RUN_CODEX_QUEUE_WAIT:-900}"
case "$QUEUE_WAIT" in ''|*[!0-9]*) echo "run-codex: RUN_CODEX_QUEUE_WAIT must be a whole number of seconds, got '$QUEUE_WAIT'" >&2; exit 2 ;; esac
QUEUE_STEP="$(_posint "${RUN_CODEX_QUEUE_STEP:-15}" RUN_CODEX_QUEUE_STEP)" || exit 2
_codex_procs() { ps -Ao command= 2>/dev/null | grep -c '[c]odex exec' || true; }
_free_pct() {
  command -v vm_stat >/dev/null 2>&1 || { printf 'unavailable'; return 0; }
  vm_stat 2>/dev/null | awk '
    /^Pages free/        { gsub(/\./, "", $3); free  = $3 }
    /^Pages inactive/    { gsub(/\./, "", $3); inact = $3 }
    /^Pages speculative/ { gsub(/\./, "", $3); spec  = $3 }
    /^Pages active/      { gsub(/\./, "", $3); act   = $3 }
    /^Pages wired down/  { gsub(/\./, "", $4); wired = $4 }
    END { tot = free + inact + spec + act + wired
          if (tot > 0) printf "%d", ((free + inact + spec) * 100) / tot; else printf "unavailable" }'
}
_queued=0
while :; do
  _running="$(_codex_procs)"
  [ "$_running" -lt "$CODEX_CAP" ] && break
  if [ "$_queued" -ge "$QUEUE_WAIT" ]; then
    echo "run-codex: $_running 'codex exec' processes are already running on this machine (cap $CODEX_CAP)," >&2
    echo "run-codex: and ${QUEUE_WAIT}s of queueing did not clear it. Refusing rather than adding to a load" >&2
    echo "run-codex: that gets whole jobs reaped. Raise RUN_CODEX_MAX_CODEX_PROCS deliberately if this" >&2
    echo "run-codex: machine can take it. Nothing has been spent." >&2
    exit 2
  fi
  [ "$_queued" -eq 0 ] && echo "run-codex: $_running 'codex exec' processes running (cap $CODEX_CAP) -- queueing up to ${QUEUE_WAIT}s before spending anything." >&2
  sleep "$QUEUE_STEP"
  _queued=$((_queued + QUEUE_STEP))
done
echo "[preflight] codex processes $(_codex_procs)/$CODEX_CAP - free memory $(_free_pct)% (recorded, NOT gated) - queued ${_queued}s" >&2

group_alive() { pgrep -g "$1" >/dev/null 2>&1; }

# Kill the whole process group, escalating to SIGKILL while ANY member survives.
kill_group() {
  local pgid="$1" waited=0
  kill -TERM -"$pgid" 2>/dev/null || kill -TERM "$pgid" 2>/dev/null
  while group_alive "$pgid" && [ "$waited" -lt "$REAP_LIMIT" ]; do
    sleep 1; waited=$((waited + 1))
  done
  if group_alive "$pgid"; then
    kill -KILL -"$pgid" 2>/dev/null || kill -KILL "$pgid" 2>/dev/null
    waited=0
    while group_alive "$pgid" && [ "$waited" -lt "$REAP_LIMIT" ]; do
      sleep 1; waited=$((waited + 1))
    done
  fi
}

# --- evidence survives a kill ---------------------------------------------------------------------
# Measured 2026-09-07 (arc 8109eefe, review round 1): the harness's low-memory guard killed the one
# background job that held all three review lenses, and that SIGTERM reached every `codex exec` child
# it had launched. Three verdict files were empty and the round was lost -- yet 850 KB of reasoning
# had already been written across the three run logs, and one HIGH finding was recovered from them BY
# HAND afterwards. Nothing in the launcher said that evidence existed, and the retry path below used
# to truncate it.
#
# So an abnormal end now leaves two artifacts beside the verdict path:
#   <out-file>.salvage.txt   a bounded, ANSI-stripped tail of the reasoning stream, with its reason
#   <out-file>.partial.json  whatever codex had already written to -o, when that is non-empty
# and a retried attempt rolls the previous log to <log-file>.attempt<N> instead of truncating it.
#
# What this does NOT do, said plainly rather than left to be discovered: `codex exec -o` writes the
# structured verdict ONCE, at the end, so a killed run has no findings to check-point and this cannot
# recover a verdict. What it preserves is the EVIDENCE a successor adjudicates -- and a killed run's
# reasoning is a LEAD to reproduce, never a finding to accept.
SALVAGE_TAIL_LINES="$(_posint "${RUN_CODEX_SALVAGE_LINES:-400}" RUN_CODEX_SALVAGE_LINES)" || exit 2
_salvage() {
  _reason="$1"
  if [ -n "${TMP_OUT:-}" ] && [ -s "${TMP_OUT:-/nonexistent}" ]; then
    cp -f "$TMP_OUT" "$OUT.partial.json" 2>/dev/null || true
  fi
  [ -s "$LOG" ] || return 0
  _esc="$(printf '\033')"
  {
    echo "run-codex salvage -- this is EVIDENCE, not a verdict."
    echo "reason:  $_reason"
    echo "arc:     ${ARC:-<none>}   track: ${TRACK:-<none>}   round: ${ROUND:-<none>}"
    echo "verdict: $OUT (never written)"
    echo "log:     $LOG ($(wc -c < "$LOG" 2>/dev/null | tr -d ' ') bytes)"
    for _al in "$LOG".attempt*; do
      [ -e "$_al" ] && echo "earlier: $_al ($(wc -c < "$_al" 2>/dev/null | tr -d ' ') bytes)"
    done
    echo "Read the FULL log before acting. Everything below is a lead to REPRODUCE, never a finding to"
    echo "accept: a run that was killed never reached the stage where it judges its own findings."
    echo "---- last $SALVAGE_TAIL_LINES lines of $LOG, ANSI stripped ----"
    tail -n "$SALVAGE_TAIL_LINES" "$LOG" 2>/dev/null | sed -e "s/${_esc}\[[0-9;]*m//g"
  } > "$OUT.salvage.txt" 2>/dev/null || return 0
  echo "run-codex: EVIDENCE PRESERVED at $OUT.salvage.txt -- read it before relaunching this track." >&2
}

# `set -m` puts Codex in its own process group, which means it does NOT die with the launcher.
# Without this trap, interrupting the launcher orphans a running Codex process.
C_PID=""; TMP_OUT=""
# shellcheck disable=SC2329  # invoked indirectly by the trap installed below
on_signal() {
  local sig="$1"
  [ -n "$C_PID" ] && kill -0 "$C_PID" 2>/dev/null && kill_group "$C_PID"
  # A fleet reap looks exactly like this from in here, and it is the shape that cost round 1.
  _salvage "the launcher was terminated by SIG$sig before codex wrote its verdict"
  [ -n "$TMP_OUT" ] && rm -f "$TMP_OUT"
  echo "run-codex: terminated by SIG$sig" >&2
  trap - "$sig"
  kill -"$sig" $$ 2>/dev/null || exit 2
}
for sig in INT TERM HUP; do
  # shellcheck disable=SC2064
  trap "on_signal $sig" "$sig"
done

# A local usage error (unknown flag, unreadable --output-schema) never succeeds on retry.
non_retryable() {
  # The API-error sniff scans only the HEAD of the log: a genuine request rejection aborts
  # the run before any tool output lands, while a busy review log can QUOTE repo content
  # containing an error-shaped string — a test fixture holding a literal
  # '"type":"invalid_request_error"' spoofed the whole-log grep on 2026-08-04 and turned a
  # retryable wedge into "non-retryable".
  head -100 "$LOG" 2>/dev/null | grep -q '"code": *"invalid_json_schema"\|"type": *"invalid_request_error"' && return 0
  # Same rule for the CLI usage errors, and every alternative is ANCHORED: on 2026-09-02 a
  # reviewer `cat -n`-ed this very file into its log, the unanchored 'unrecognized subcommand'
  # matched the quoted grep below, and a healthy 8-minute review was abandoned as "non-retryable".
  head -100 "$LOG" 2>/dev/null | grep -q '^error: unexpected argument\|^error: invalid value\|^error: unrecognized subcommand\|^Failed to read output schema file' && return 0
  return 1
}

for attempt in $(seq 1 "$ATTEMPTS"); do
  # Same directory as $OUT so the promotion is a true same-filesystem rename, never a
  # cross-device copy that is observable while partial.
  TMP_OUT="$(mktemp "$OUT_DIR/.run-codex-out.XXXXXX")" || { echo "run-codex: mktemp failed in $OUT_DIR" >&2; exit 2; }
  # A retry used to truncate the log, so attempt 2 destroyed the only record of why attempt 1 failed
  # -- the same evidence _salvage exists to keep, thrown away by the recovery path itself. Roll it
  # instead. The artifact lock covers <log-file>; these siblings are fresh paths nobody else holds,
  # and they are cleared at the start of the next RUN, not of the next attempt.
  if [ "$attempt" -gt 1 ] && [ -s "$LOG" ]; then
    mv -f "$LOG" "$LOG.attempt$((attempt - 1))" 2>/dev/null || true
  fi
  : > "$LOG"

  codex exec -s "$SANDBOX" -C "$WORKDIR" --skip-git-repo-check -o "$TMP_OUT" "$@" - < "$PROMPT" > "$LOG" 2>&1 &
  C_PID=$!
  STALE=0; KILLED=0

  while kill -0 "$C_PID" 2>/dev/null; do
    poll_wait "$POLL"
    if find "$LOG" -newermt "-${IDLE_WINDOW} seconds" 2>/dev/null | grep -q .; then
      STALE=0
    else
      STALE=$((STALE + 1))
    fi
    if [ "$STALE" -ge "$STALL_LIMIT" ]; then
      echo "[watchdog] log idle ~$((POLL * STALL_LIMIT))s; killing process group (attempt $attempt)" >> "$LOG"
      kill_group "$C_PID"
      KILLED=1
      break
    fi
  done

  if [ "$KILLED" -eq 1 ]; then
    RC=124
    # Only reap if the leader is actually gone; a survivor must not turn `wait` into a hang.
    if kill -0 "$C_PID" 2>/dev/null; then
      echo "run-codex: process group $C_PID survived SIGKILL; abandoning it rather than blocking" >&2
    else
      wait "$C_PID" 2>/dev/null
    fi
  else
    wait "$C_PID" 2>/dev/null
    RC=$?
  fi

  # Success requires BOTH a clean exit and a non-empty regular file.
  if [ "$RC" -eq 0 ] && [ -f "$TMP_OUT" ] && [ -s "$TMP_OUT" ]; then
    if mv -f "$TMP_OUT" "$OUT"; then
      # An earlier attempt in THIS run may have left a partial answer beside the verdict path.
      # A promoted verdict makes it a dead lead, and a dead lead sitting next to a real verdict is
      # exactly the confusion the per-run clearing at the top exists to prevent.
      rm -f "$OUT.partial.json" 2>/dev/null || true
      echo "[watchdog] verdict written on attempt $attempt"
      # Report the tier the run ACTUALLY used, read from codex's own banner, never inferred
      # from the flags we passed. The preflight refuses an unknown -p, but an explicit
      # -m/-c can still land somewhere unintended, and "effort: none" is the signature of a
      # request that resolved to the base config.
      # codex colorizes the banner labels ("\e[1mmodel:\e[0m gpt-..."), so the labels are NOT
      # at the start of the line in bytes. Strip ANSI first or both reads return empty and the
      # tier check reports "unknown" on every single run — a verification that always abstains
      # is worse than none, because it reads like a check that ran.
      _banner="$(sed -e 's/\x1b\[[0-9;]*m//g' "$LOG" 2>/dev/null)"
      RAN_MODEL="$(printf '%s\n' "$_banner"  | sed -n 's/^[[:space:]]*model:[[:space:]]*//p'            | head -1)"
      RAN_EFFORT="$(printf '%s\n' "$_banner" | sed -n 's/^[[:space:]]*reasoning effort:[[:space:]]*//p' | head -1)"
      echo "[watchdog] tier actually used: model=${RAN_MODEL:-unknown} effort=${RAN_EFFORT:-unknown}"
      # A check that cannot read the banner has verified NOTHING, and "unknown" printed into a log
      # is not a verdict about the tier -- it is the absence of one. This used to exit 0, so a run
      # whose banner never appeared was promoted exactly like a verified one. There are only two
      # honest outcomes: the banner names the tier, or the run is quarantined.
      _tier_void=""
      if [ -z "$RAN_MODEL" ] || [ -z "$RAN_EFFORT" ]; then
        _tier_void="codex printed no model/reasoning-effort banner, so the tier this verdict came from cannot be established"
      elif [ "$RAN_EFFORT" = "none" ]; then
        _tier_void="the run resolved to reasoning effort 'none' (model=$RAN_MODEL)"
      elif [ -n "$REQ_MODEL" ] && [ "${RAN_MODEL%%[ 	]*}" != "$REQ_MODEL" ]; then
        _tier_void="the run used model '$RAN_MODEL' but '$REQ_MODEL' was requested"
      elif [ -n "$REQ_EFFORT" ] && [ "${RAN_EFFORT%%[ 	]*}" != "$REQ_EFFORT" ]; then
        _tier_void="the run used reasoning effort '$RAN_EFFORT' but '$REQ_EFFORT' was requested"
      fi
      if [ -n "$_tier_void" ]; then
        echo "run-codex: $_tier_void." >&2
        echo "run-codex: this verdict did NOT come from the tier you asked for -- it is not a" >&2
        echo "run-codex: completed review at the depth you requested, so it is quarantined." >&2
        echo "run-codex: the output is kept at $OUT.void for inspection." >&2
        mv -f "$OUT" "$OUT.void" 2>/dev/null || true
        exit 8
      fi
      if [ "$WRITE_MODE" -eq 1 ]; then
        echo "run-codex: START_SHA=$START_SHA" >&2
        echo "run-codex: commits made:" >&2
        git -C "$WORKDIR" --no-pager log --oneline "$START_SHA"..HEAD >&2 2>/dev/null
        echo "run-codex: files changed (compare against the task allowlist):" >&2
        { git -C "$WORKDIR" diff --name-only "$START_SHA"..HEAD;
          git -C "$WORKDIR" status --porcelain | awk '{print $NF}'; } 2>/dev/null | sort -u >&2
        # The task contract is atomic commits, so a clean tree is part of "done". Leftover
        # tracked-but-uncommitted edits are exactly where out-of-scope work hides, and
        # START_SHA..HEAD cannot see them. The transcript is already promoted; fail loudly.
        if [ -n "$(git -C "$WORKDIR" status --porcelain 2>/dev/null)" ]; then
          echo "run-codex: WRITE RUN LEFT AN UNCOMMITTED TREE -- task FAILED, quarantined." >&2
          git -C "$WORKDIR" status --porcelain >&2
          exit 4
        fi
        # >>> range-record-block (loop_test.py EXTRACTS and EXECUTES these exact lines; see
        # TestTheLauncherRecordsItsAuthoredRange for why a text test would not do)
        # Requirement 3: the range this run AUTHORED is recorded by the tool that created it, in
        # the same block that already fails the run over a dirty tree -- and a row that cannot be
        # written fails the run rather than leaving a silent gap. The coupling is the point: a
        # codex range nobody recorded falls into loop.py's COMPLEMENT, where the independence gate
        # then demands a CODEX review of CODEX's own code, which is the one substitution the gate
        # exists to refuse. So a missing row is a RED RUN, never a quiet hole --
        # memory couple-an-effect-to-its-write-at-the-chokepoint.
        #
        # The identity comes from the loop handshake (loop.py exports CC_LOOP_TRACK/ROUND/NAME
        # beside CC_LOOP_JOB/ARC) rather than from parsing CC_LOOP_JOB, whose shape
        # <track>.r<round>.<name>.<ms>.<pid> is ambiguous because a track label and a job name may
        # both contain a dot. `--write --one-off` is refused above, so every write run that reaches
        # here was scheduled and does carry the handshake; an absent one is a bug, not a mode.
        END_SHA="$(git -C "$WORKDIR" rev-parse HEAD)"
        if [ -z "${CC_LOOP_ARC:-}" ] || [ -z "${CC_LOOP_TRACK:-}" ] || [ -z "${CC_LOOP_NAME:-}" ]; then
          echo "run-codex: WRITE RUN CANNOT RECORD ITS AUTHORED RANGE: the loop handshake supplied" >&2
          echo "run-codex: no CC_LOOP_ARC/CC_LOOP_TRACK/CC_LOOP_NAME, so the row has no identity to" >&2
          echo "run-codex: be filed under. Task FAILED rather than silently unattributed." >&2
          exit 4
        fi
        if ! python3 "$HERE/loop.py" range record --arc "$CC_LOOP_ARC" --track "$CC_LOOP_TRACK" \
               --task "$CC_LOOP_NAME" --party codex \
               --start-sha "$START_SHA" --end-sha "$END_SHA" >&2; then
          echo "run-codex: WRITE RUN COULD NOT RECORD ITS AUTHORED RANGE $START_SHA..$END_SHA." >&2
          echo "run-codex: the commits are real and in the tree; the row saying CODEX wrote them is" >&2
          echo "run-codex: not. Task FAILED on purpose -- see the comment above this check. Record it" >&2
          echo "run-codex: by hand before closing the round:" >&2
          echo "run-codex:   python3 $HERE/loop.py range record --arc $CC_LOOP_ARC --track $CC_LOOP_TRACK --task $CC_LOOP_NAME --party codex --start-sha $START_SHA --end-sha $END_SHA" >&2
          exit 4
        fi
        # <<< range-record-block
      fi
      exit 0
    fi
    echo "run-codex: could not promote output to $OUT" >&2
    rm -f "$TMP_OUT" "$OUT"
    exit 2
  fi

  # An attempt that ANSWERED and then failed holds the single most useful thing a lost round can
  # leave behind. The temp file is dropped on the next line, so it is copied out FIRST: by the time
  # the loop gives up, there is nothing left for _salvage to find.
  [ -s "$TMP_OUT" ] && cp -f "$TMP_OUT" "$OUT.partial.json" 2>/dev/null
  rm -f "$TMP_OUT"

  if non_retryable; then
    _salvage "a non-retryable error ended attempt $attempt"
    echo "[watchdog] non-retryable error on attempt $attempt; not retrying" >&2
    grep -m1 '"message"\|^error:\|Failed to read output schema file' "$LOG" >&2
    exit 3
  fi

  if [ "$attempt" -lt "$ATTEMPTS" ]; then
    echo "[watchdog] attempt $attempt of $ATTEMPTS failed (rc=$RC, no usable verdict); retrying" >> "$LOG"
  else
    echo "[watchdog] attempt $attempt of $ATTEMPTS failed (rc=$RC, no usable verdict); no retry left" >> "$LOG"
  fi
done

if [ "$WRITE_MODE" -eq 1 ]; then
  _salvage "a mutating run failed and is never retried"
  echo "run-codex: MUTATING RUN FAILED. Worktree left AS-IS for inspection, not retried." >&2
  echo "run-codex: START_SHA=$START_SHA -- diff it against HEAD to see what landed." >&2
  git -C "$WORKDIR" --no-pager log --oneline "$START_SHA"..HEAD >&2 2>/dev/null
  git -C "$WORKDIR" status --porcelain >&2 2>/dev/null
  exit 1
fi
_salvage "all $ATTEMPTS attempts ended without a usable verdict"
echo "[watchdog] $ATTEMPTS attempts exhausted, no verdict" >&2
exit 1
