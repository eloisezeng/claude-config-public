#!/usr/bin/env bash
# sync.sh runs unattended from launchd/systemd, so a git failure it swallows is
# a failure nobody ever sees: the repo silently stops syncing while every new
# session still believes it is current. It previously ran every git step as
# `... 2>/dev/null || true`, which made a rebase conflict between two machines
# indistinguishable from a clean no-op.
#
# These tests pin the contract: real failures exit non-zero, say why, and leave
# the repository mid-operation so it can be diagnosed — while the two states
# that are NOT failures (nothing to do, and being offline) stay quiet and exit 0.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
fail=0

SANDBOX="$(mktemp -d)"
trap 'rm -rf "$SANDBOX"' EXIT

# sync.sh resolves its repo from its own location and writes its log to a
# per-OS state dir, so each case gets a throwaway HOME and a copied script.
export HOME="$SANDBOX/home"
mkdir -p "$HOME"

# ...and its own $TMPDIR. sync.sh puts its lock -- and the mail-dedupe stamp --
# under ${TMPDIR:-/tmp}, which is MACHINE-GLOBAL: any second sync on the box,
# another suite's or the real one's, makes the runs below exit 0 having done and
# logged nothing, and the assertions then fail for a reason that has nothing to
# do with the code under test. A sandbox TMPDIR gives this suite its own lock
# namespace -- and stops it deleting a lock a LIVE sync is holding.
export TMPDIR="$SANDBOX/tmp"
mkdir -p "$TMPDIR"
case "$(uname)" in
  Darwin) LOG_FILE="$HOME/Library/Logs/claude-config-sync.log" ;;
  *)      LOG_FILE="$HOME/.local/state/claude-config-sync.log" ;;
esac

git init -q --bare "$SANDBOX/remote.git"

# A clone that carries its own copy of the script under test.
make_clone() {
  git clone -q "$SANDBOX/remote.git" "$SANDBOX/$1"
  git -C "$SANDBOX/$1" config user.email "$1@test"
  git -C "$SANDBOX/$1" config user.name  "$1"
  cp "$REPO/sync.sh" "$SANDBOX/$1/sync.sh"
  # sync.sh refuses to push unless bin/remote-visibility.sh can tell it the remote is not
  # world-readable, and a missing helper is itself a refusal. A clone without bin/ would test a
  # broken install, not the script.
  mkdir -p "$SANDBOX/$1/bin"
  cp "$REPO/bin/remote-visibility.sh" "$SANDBOX/$1/bin/remote-visibility.sh"
}

# Each run needs its own lock dir, or the second call exits 0 as "another run
# holds the lock" and the assertion below would pass for the wrong reason.
run_sync() {
  rm -rf "${TMPDIR:-/tmp}/claude-config-sync.lock.d"
  ( cd "$SANDBOX/$1" && bash ./sync.sh >"$SANDBOX/out.$1" 2>&1 )
}

check() {
  if [ "$1" = "$2" ]; then echo "  ok: $3"; else
    echo "FAIL: $3 (expected '$2', got '$1')"; fail=1
  fi
}

in_rebase() {
  local gd; gd="$(git -C "$SANDBOX/$1" rev-parse --git-dir)"
  [ -e "$SANDBOX/$1/$gd/rebase-merge" ] || [ -e "$SANDBOX/$1/$gd/rebase-apply" ]
}

# Banners are recorded, not displayed (sync.sh's test seam), so they can be counted.
export CLAUDE_CONFIG_SYNC_NOTIFY_LOG="$SANDBOX/banners"
NOTIFIED="$(dirname "$LOG_FILE")/claude-config-sync.notified"
banners() { [ -f "$CLAUDE_CONFIG_SYNC_NOTIFY_LOG" ] && wc -l < "$CLAUDE_CONFIG_SYNC_NOTIFY_LOG" | tr -d ' ' || echo 0; }

make_clone a
printf 'one\n' > "$SANDBOX/a/CLAUDE.md"
# The REAL .gitattributes, since its union rule for MEMORY.md is under test.
cp "$REPO/.gitattributes" "$SANDBOX/a/.gitattributes"
mkdir -p "$SANDBOX/a/memories/global"
printf '# Memory index\n\n- [seed](seed.md)\n' > "$SANDBOX/a/memories/global/MEMORY.md"
git -C "$SANDBOX/a" add -A && git -C "$SANDBOX/a" commit -qm init
git -C "$SANDBOX/a" push -q origin HEAD:main
git -C "$SANDBOX/a" branch -q --set-upstream-to=origin/main 2>/dev/null

echo "case 1: a local edit commits and pushes, exit 0"
printf 'two\n' >> "$SANDBOX/a/CLAUDE.md"
run_sync a; check "$?" 0 "clean sync exits 0"
# Matches the log line `pushed <short-sha>`, not the bare word: the push-refusal message also
# contains "pushed", which made this assertion pass on a run that pushed nothing.
grep -qE 'pushed [0-9a-f]{7,}' "$LOG_FILE" 2>/dev/null \
  && echo "  ok: logged the push" || { echo "FAIL: no push logged"; fail=1; }

echo "case 2: nothing to do stays quiet, exit 0"
run_sync a; check "$?" 0 "no-op sync exits 0"

echo "case 3: a conflicting edit on another machine FAILS LOUDLY"
make_clone b
git -C "$SANDBOX/b" config user.email b@test
# Both machines change the same line; b pushes first, so a's sync must rebase
# onto a conflicting commit.
printf 'from-b\n' > "$SANDBOX/b/CLAUDE.md"
git -C "$SANDBOX/b" commit -qam "b edit"
git -C "$SANDBOX/b" push -q
printf 'from-a\n' > "$SANDBOX/a/CLAUDE.md"
run_sync a; rc=$?
check "$rc" 1 "conflicting sync exits non-zero"
grep -q 'FAILED' "$LOG_FILE" 2>/dev/null \
  && echo "  ok: logged FAILED" || { echo "FAIL: conflict not logged as FAILED"; fail=1; }
grep -qi 'conflict' "$SANDBOX/out.a" \
  && echo "  ok: told the user it was a conflict" \
  || { echo "FAIL: stderr did not name the conflict"; cat "$SANDBOX/out.a"; fail=1; }

echo "case 4: the conflicted rebase is CANCELLED, and the local commit is kept"
# 2026-11-14: this case used to require the opposite -- the rebase LEFT open -- and
# that rule stopped the real backup for twelve days, because every later run refuses
# a repo that is mid-rebase. Both sides survive as commits, so nothing is lost.
if in_rebase a; then
  echo "FAIL: the conflicted rebase was left open; every later run will refuse"; fail=1
else
  echo "  ok: no rebase left in progress"
fi
git -C "$SANDBOX/a" show HEAD:CLAUDE.md | grep -qx 'from-a' \
  && echo "  ok: the local edit is still committed" \
  || { echo "FAIL: the local edit was lost"; fail=1; }
check "$(banners)" 1 "the failure showed exactly one banner"

echo "case 5: the same failure on the next run retries, and shows no second banner"
run_sync a; rc=$?
check "$rc" 1 "the retried conflict still exits non-zero"
in_rebase a && { echo "FAIL: the retry left a rebase open"; fail=1; }
check "$(banners)" 1 "the repeated failure added no banner"

echo "case 6: a repo already mid-rebase (by hand, or an older sync) is refused"
( cd "$SANDBOX/a" && git pull -q --rebase >/dev/null 2>&1 )
in_rebase a || { echo "FAIL: could not set up a hand-made rebase"; fail=1; }
run_sync a; rc=$?
check "$rc" 1 "sync on an unfinished rebase exits non-zero"
grep -qi 'unfinished' "$SANDBOX/out.a" \
  && echo "  ok: named the unfinished operation" \
  || { echo "FAIL: did not name the unfinished operation"; cat "$SANDBOX/out.a"; fail=1; }
check "$(banners)" 2 "a DIFFERENT failure shows its own banner"
run_sync a
check "$(banners)" 2 "...and only once"

echo "case 7: after recovery, the banner record is cleared"
git -C "$SANDBOX/a" rebase --abort 2>/dev/null
git -C "$SANDBOX/a" reset -q --hard origin/main
run_sync a; check "$?" 0 "a clean run after recovery exits 0"
[ -e "$NOTIFIED" ] && { echo "FAIL: the banner record survived a clean run"; fail=1; } \
  || echo "  ok: banner record cleared"

echo "case 8: both machines appending to MEMORY.md is NOT a conflict"
git -C "$SANDBOX/b" pull -q --rebase
printf -- '- [from b](b.md)\n' >> "$SANDBOX/b/memories/global/MEMORY.md"
git -C "$SANDBOX/b" commit -qam "b memory" && git -C "$SANDBOX/b" push -q
printf -- '- [from a](a.md)\n' >> "$SANDBOX/a/memories/global/MEMORY.md"
run_sync a; check "$?" 0 "concurrent index additions sync cleanly"
idx="$(git -C "$SANDBOX/a" show origin/main:memories/global/MEMORY.md)"
case "$idx" in *'from a'*) ;; *) echo "FAIL: a's line missing from the remote"; fail=1;; esac
case "$idx" in *'from b'*) ;; *) echo "FAIL: b's line missing from the remote"; fail=1;; esac

echo "case 9: an exact duplicate index line is removed; a differing one is kept"
printf -- '- [from b](b.md)\n- [from b](b.md) reworded\n' >> "$SANDBOX/a/memories/global/MEMORY.md"
run_sync a; check "$?" 0 "dedupe sync exits 0"
idx="$(git -C "$SANDBOX/a" show origin/main:memories/global/MEMORY.md)"
check "$(printf '%s\n' "$idx" | grep -cx -- '- \[from b\](b.md)')" 1 "the exact duplicate is gone"
check "$(printf '%s\n' "$idx" | grep -c -- 'reworded')" 1 "the differing line is kept"

echo "case 10: a checkout behind a fetch made by someone else still pulls"
git -C "$SANDBOX/b" pull -q --rebase
printf 'b again\n' >> "$SANDBOX/b/CLAUDE.md"
git -C "$SANDBOX/b" commit -qam "b again" && git -C "$SANDBOX/b" push -q
git -C "$SANDBOX/a" fetch -q        # the remote-tracking ref now already equals the remote tip
run_sync a; check "$?" 0 "sync behind a foreign fetch exits 0"
check "$(git -C "$SANDBOX/a" rev-parse HEAD)" "$(git -C "$SANDBOX/a" rev-parse origin/main)" \
  "the checkout caught up with the remote"

echo "case 11: a conflict failure writes the PERSISTENT ops lane, and a clean run closes it"
# The gap this pins: ops_lane_open was reachable ONLY from the auth/ownership branch,
# so a conflict raised one expiring toast -- suppressed on every repeat by notify() --
# and wrote nothing any later session would see. No case above could see THAT either,
# because this sandbox HOME has no ~/.claude/ops/lanes at all, which makes
# ops_lane_open return early: the test and the code were blind in the same place.
# Measured 2026-11-20: the real repo sat 79 commits unbacked for two days behind one
# CLAUDE.md conflict, with "banner not repeated" as the only trace.
OPS_LANE="$HOME/.claude/ops/lanes/config-backup-broken.md"
mkdir -p "$(dirname "$OPS_LANE")"
[ -e "$OPS_LANE" ] && { echo "FAIL: the lane existed before the failure, so its presence proves nothing"; fail=1; }
git -C "$SANDBOX/b" pull -q --rebase
printf 'b conflicts\n' > "$SANDBOX/b/CLAUDE.md"
git -C "$SANDBOX/b" commit -qam "b conflict" && git -C "$SANDBOX/b" push -q
printf 'a conflicts\n' > "$SANDBOX/a/CLAUDE.md"
run_sync a; check "$?" 1 "the conflict exits non-zero"
if [ -f "$OPS_LANE" ]; then
  echo "  ok: the failure wrote the persistent lane"
  grep -q '^status: open' "$OPS_LANE" \
    && echo "  ok: the lane reads open" \
    || { echo "FAIL: the lane does not read open, so no listing shows it"; fail=1; }
  grep -qi 'conflict' "$OPS_LANE" \
    && echo "  ok: the lane names what broke" \
    || { echo "FAIL: the lane does not say what broke"; cat "$OPS_LANE"; fail=1; }
else
  echo "FAIL: a conflict failure wrote no lane, so no later session is ever told"; fail=1
fi
# ...and a clean run closes it -- including one with NOTHING LEFT TO PUSH, which the
# push-path ops_lane_close cannot reach. Resetting onto the remote is exactly that run.
git -C "$SANDBOX/a" reset -q --hard origin/main
run_sync a; check "$?" 0 "the recovery run exits 0"
grep -q '^status: closed' "$OPS_LANE" \
  && echo "  ok: the recovery closed the lane" \
  || { echo "FAIL: the lane stayed open after a clean run, so the backup reads broken for ever"; cat "$OPS_LANE"; fail=1; }

echo "case 12: being offline is NOT a failure"
git -C "$SANDBOX/a" remote set-url origin "$SANDBOX/does-not-exist.git"
run_sync a; check "$?" 0 "unreachable remote exits 0"
grep -q 'offline or remote unreachable' "$LOG_FILE" 2>/dev/null \
  && echo "  ok: logged the skip" || { echo "FAIL: offline skip not logged"; fail=1; }

[ "$fail" -eq 0 ] && echo "PASS: sync failures are visible and diagnosable"
exit "$fail"
