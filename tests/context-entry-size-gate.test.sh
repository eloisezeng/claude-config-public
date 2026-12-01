#!/usr/bin/env bash
# Tests for hooks/context-entry-size-gate.mjs and `context-budget.py --check-entries`.
#
# The gate REFUSES writes, so the assertions that matter most are the ones proving it refuses only
# what it should: an in-budget entry, a file it does not govern, and an unreadable measurement all
# have to pass through. The positive control is the real 2026-11-16 event -- a 1,241 B working
# directive written into CLAUDE.md -- and the limit-provenance case proves the ceiling comes from
# bin/context-budget.json rather than from a second copy of the number inside the hook.
#
# Hook payloads are handed over as FILES, never piped. A pipe into a hook that exits early breaks
# with EPIPE on the writer, and the first version of this probe read that as the hook allowing a
# write it had in fact refused -- the probe was the defective party, not the subject.
set -uo pipefail
REPO="$HOME/dotfiles/claude"

# Snapshot the files section 7 asserts this suite leaves alone. That assertion used to be
# `git diff --quiet`, which is a claim about the WORKING TREE rather than about this suite:
# an operator holding uncommitted edits to CLAUDE.md read as "this suite modified a tracked
# file", accusing the one party that had done nothing. Compare before against after instead,
# so the assertion's subject is the suite (measured 2026-11-20: a memory addition awaiting
# commit reddened this suite while every other memory-store guard was green).
GUARDED_FILES=(CLAUDE.md memories/global/MEMORY.md bin/context-budget.json)
guarded_digest() { ( cd "$REPO" && shasum -a 256 "${GUARDED_FILES[@]}" 2>&1 ); }
GUARDED_BEFORE="$(guarded_digest)"
HOOK="$REPO/hooks/context-entry-size-gate.mjs"
TOOL="$REPO/bin/context-budget.py"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export CONTEXT_ENTRY_GATE_STATE="$TMP/state"
fails=0
ok() { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }

# A payload file, so nothing is piped into the hook.
payload() { # $1=out  $2=event  $3=tool  $4=file_path  $5=content-or-old  $6=new
  python3 - "$@" <<'PY'
import json, sys
out, event, tool, path, a, b = sys.argv[1:7]
ti = {"file_path": path}
if tool == "Write":
    ti["content"] = a
elif tool == "Edit":
    ti["old_string"], ti["new_string"] = a, b
json.dump({"hook_event_name": event, "tool_name": tool, "tool_input": ti,
           "session_id": "test-session"}, open(out, "w"))
PY
}
run_hook() { node "${2:-$HOOK}" < "$1" 2>"$TMP/err"; }

# The limit, the fixtures and every asserted number come from ONE place: the
# baseline file the hook itself reads. Restating 977/1200/900 as literals is what
# made this test go stale the first time the ratchet moved.
LIMIT=$(python3 -c "import json;print(json.load(open('$REPO/bin/context-budget.json'))['limits']['directive_max_bytes'])")
BIG="$(python3 -c "print('x'*($LIMIT+500))")"
FITS="$(python3 -c "print('x'*($LIMIT-100))")"
# As the tool prints them: thousands separated, the bullet's 2 bytes included.
BIG_B=$(python3 -c "print(f'{$LIMIT+502:,}')")
FITS_B=$(python3 -c "print(f'{$LIMIT-98:,}')")
LIMIT_B=$(python3 -c "print(f'{$LIMIT:,}')")
# Section 4 lowers the copy's limit below the IN-BUDGET fixture, so the same
# directive that just passed must then be refused.
LOWER=$(( LIMIT - 200 ))
LOWER_B=$(python3 -c "print(f'{$LOWER:,}')")
DIRECTIVES_BIG="## Working directives
- $BIG"
DIRECTIVES_OK="## Working directives
- $FITS"

# ---- 1. the pure parts ------------------------------------------------------------------------
mkdir -p "$TMP/a-project"
TMPDIR_FOR_TEST="$TMP" node --input-type=module -e '
import { isGuarded, proposedContent } from "'"$HOOK"'"
let bad = 0
const eq = (got, want, label) => {
  const a = JSON.stringify(got), b = JSON.stringify(want)
  if (a !== b) { console.log(`  FAIL ${label}: got ${a}, wanted ${b}`); bad++ } else console.log(`  ok   ${label}`)
}
const R = "'"$REPO"'"
eq(isGuarded(`${R}/CLAUDE.md`), true, "CLAUDE.md in this repo is guarded")
eq(isGuarded(`${R}/memories/global/MEMORY.md`), true, "the global MEMORY.md index is guarded")
eq(isGuarded(`${process.env.TMPDIR_FOR_TEST}/a-project/CLAUDE.md`), false,
   "a PROJECT-s own CLAUDE.md is NOT guarded by this repo-s ratchet")
eq(isGuarded(`${R}/memories/global/some-memory.md`), false, "a memory BODY is not an index line")
eq(isGuarded(`${process.env.HOME}/.claude/CLAUDE.md`), true,
   "THE SYMLINK a session actually edits is guarded: ~/.claude/CLAUDE.md points at the repo file")
eq(isGuarded(""), false, "an empty path is not guarded")
eq(isGuarded(undefined), false, "a missing path is not guarded")
eq(proposedContent("Write", { content: "abc" }), "abc", "a Write supplies its whole content")
eq(proposedContent("Edit", { file_path: "/x", old_string: "a", new_string: "b" },
   () => "aaa"), "baa", "an Edit replaces the first occurrence")
eq(proposedContent("Edit", { file_path: "/x", old_string: "a", new_string: "b", replace_all: true },
   () => "aaa"), "bbb", "replace_all replaces every occurrence")
eq(proposedContent("Edit", { file_path: "/x", old_string: "zzz", new_string: "b" },
   () => "aaa"), null, "an Edit whose old text is absent yields null, leaving that refusal to the tool")
eq(proposedContent("Bash", { command: "echo hi" }), null, "a tool that is neither Edit nor Write yields null")
eq(proposedContent("Write", {}), null, "a Write with no content yields null")
process.exit(bad === 0 ? 0 : 1)
' || fails=$((fails+1))

# ---- 2. the measuring mode --------------------------------------------------------------------
printf '%s\n' "$DIRECTIVES_BIG" > "$TMP/big.md"
printf '%s\n' "$DIRECTIVES_OK" > "$TMP/ok.md"
python3 "$TOOL" --check-entries "$REPO/CLAUDE.md" --content-from "$TMP/big.md" >/dev/null 2>"$TMP/e"; ec=$?
if [ "$ec" -eq 1 ] && grep -q "$BIG_B B" "$TMP/e" && grep -q "over the $LIMIT_B B limit" "$TMP/e"; then
  ok "POSITIVE CONTROL: an oversized directive is reported with its size and overage"
else
  bad "the oversized directive was not reported (exit $ec): $(head -2 "$TMP/e")"
fi
python3 "$TOOL" --check-entries "$REPO/CLAUDE.md" --content-from "$TMP/ok.md" >/dev/null 2>&1 \
  && ok "an in-budget directive passes" || bad "an in-budget directive was refused"
printf 'hello\n' > "$TMP/unrelated.md"
python3 "$TOOL" --check-entries "$TMP/unrelated.md" >/dev/null 2>&1 \
  && ok "a path the ratchet does not govern passes" || bad "an ungoverned path was refused"
python3 "$TOOL" --check-entries "$TMP/absent-and-ungoverned.md" >/dev/null 2>&1 \
  && ok "an ungoverned path that does not even exist is still not this tool-s business" \
  || bad "a missing ungoverned path was treated as unreadable"
python3 "$TOOL" --check-entries "$REPO/CLAUDE.md" --content-from "$TMP/missing.md" >/dev/null 2>&1; ec=$?
[ "$ec" -eq 2 ] && ok "unreadable content exits 2, which every caller must treat as allow" \
  || bad "unreadable content exited $ec, not 2"
python3 "$TOOL" --check-entries "$REPO/CLAUDE.md" >/dev/null 2>&1 \
  && ok "the live CLAUDE.md passes its own gate" || bad "the live CLAUDE.md fails its own gate"
python3 "$TOOL" --check-entries "$REPO/memories/global/MEMORY.md" >/dev/null 2>&1 \
  && ok "the live MEMORY.md passes its own gate" || bad "the live MEMORY.md fails its own gate"

# ---- 3. the gate, end to end ------------------------------------------------------------------
payload "$TMP/p1.json" PreToolUse Write "$REPO/CLAUDE.md" "$DIRECTIVES_BIG" ""
run_hook "$TMP/p1.json"; ec=$?
if [ "$ec" -eq 2 ] && grep -q "over the $LIMIT_B B limit" "$TMP/err"; then
  ok "POSITIVE CONTROL: the gate REFUSES a write adding a $BIG_B B directive"
else
  bad "the gate did not refuse the oversized write (exit $ec)"
fi
payload "$TMP/p2.json" PreToolUse Write "$REPO/CLAUDE.md" "$DIRECTIVES_OK" ""
run_hook "$TMP/p2.json"; ec=$?
[ "$ec" -eq 0 ] && ok "NEGATIVE CONTROL: an in-budget write is allowed" \
  || bad "an in-budget write was refused (exit $ec)"
payload "$TMP/p3.json" PreToolUse Write "$TMP/other-CLAUDE.md" "$DIRECTIVES_BIG" ""
run_hook "$TMP/p3.json"; ec=$?
[ "$ec" -eq 0 ] && ok "NEGATIVE CONTROL: the same oversized content elsewhere is allowed" \
  || bad "a write to an ungoverned file was refused (exit $ec)"
payload "$TMP/p4.json" PreToolUse Bash "$REPO/CLAUDE.md" "$DIRECTIVES_BIG" ""
run_hook "$TMP/p4.json"; ec=$?
[ "$ec" -eq 0 ] && ok "NEGATIVE CONTROL: a tool whose result cannot be predicted is allowed" \
  || bad "an unpredictable tool was refused (exit $ec)"
# An Edit that INTRODUCES the overflow, against the real file's real text.
# A bullet from INSIDE '## Working directives'. The first '- ' line in the whole file belongs to an
# earlier section, and replacing THAT with an oversized bullet is correctly allowed -- which is how
# this test first failed while the gate was right.
FIRST="$(python3 -c "
import sys; sys.path.insert(0, '$REPO/bin')
import importlib.util
spec = importlib.util.spec_from_file_location('cb', '$REPO/bin/context-budget.py')
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
print(m.bullets(m.section(open('$REPO/CLAUDE.md').read(), '## Working directives'))[0])
")"
[ -n "$FIRST" ] && ok "found a real directive to use as an edit anchor" || bad "no directive anchor"
payload "$TMP/p5.json" PreToolUse Edit "$REPO/CLAUDE.md" "$FIRST" "- $BIG"
run_hook "$TMP/p5.json"; ec=$?
[ "$ec" -eq 2 ] && ok "an EDIT that would introduce an overflow is refused" \
  || bad "an overflowing edit was allowed (exit $ec)"
payload "$TMP/p6.json" PreToolUse Edit "$REPO/CLAUDE.md" "$FIRST" "- $FITS"
run_hook "$TMP/p6.json"; ec=$?
[ "$ec" -eq 0 ] && ok "an EDIT that stays in budget is allowed" \
  || bad "an in-budget edit was refused (exit $ec)"

# ---- 4. the ceiling comes from the baseline file, not from a literal in the hook ---------------
# The whole tree is copied so the hook resolves ITS OWN repo root, which is what makes this a test
# of the real resolution rather than of a second copy of the rule.
C="$TMP/copy"
mkdir -p "$C/bin" "$C/hooks" "$C/memories/global"
cp "$TOOL" "$REPO/bin/context-budget.json" "$C/bin/"
cp "$HOOK" "$C/hooks/"
printf '%s\n' "$DIRECTIVES_OK" > "$C/CLAUDE.md"
printf -- '- [x](x.md) - hook\n' > "$C/memories/global/MEMORY.md"
payload "$TMP/p7.json" PreToolUse Write "$C/CLAUDE.md" "$DIRECTIVES_OK" ""
run_hook "$TMP/p7.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
[ "$ec" -eq 0 ] && ok "the copied tree allows a $FITS_B B directive at the real $LIMIT_B B limit" \
  || bad "the copy refused an in-budget directive (exit $ec)"
python3 -c "
import json; p='$C/bin/context-budget.json'
d=json.load(open(p)); d['limits']['directive_max_bytes']=$LOWER; json.dump(d,open(p,'w'))
"
run_hook "$TMP/p7.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
if [ "$ec" -eq 2 ] && grep -q "over the $LOWER_B B limit" "$TMP/err"; then
  ok "LIMIT PROVENANCE: lowering the json to $LOWER_B B refuses the SAME $FITS_B B directive"
else
  bad "the hook ignored the baseline file, so it holds its own copy of the limit (exit $ec)"
fi

# ---- 5. fail open when the measuring tool is gone ---------------------------------------------
rm "$C/bin/context-budget.py"
payload "$TMP/p8.json" PreToolUse Write "$C/CLAUDE.md" "$DIRECTIVES_BIG" ""
run_hook "$TMP/p8.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
[ "$ec" -eq 0 ] && ok "FAIL OPEN: with the measuring tool missing, the write is allowed" \
  || bad "a missing tool wedged the author (exit $ec)"

# ---- 6. the Stop half: tells once, does not nag ----------------------------------------------
cp "$TOOL" "$C/bin/"
printf '%s\n' "$DIRECTIVES_BIG" > "$C/CLAUDE.md"
printf '{"hook_event_name":"Stop","session_id":"stop-test"}' > "$TMP/s1.json"
run_hook "$TMP/s1.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
if [ "$ec" -eq 2 ] && grep -q 'over the' "$TMP/err"; then
  ok "the Stop half reports an overflow that arrived by some other route"
else
  bad "the Stop half missed an overflow in the file (exit $ec)"
fi
run_hook "$TMP/s1.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
[ "$ec" -eq 0 ] && ok "NO NAG: the same overflow is not reported twice to one session" \
  || bad "the Stop half nags every turn (exit $ec)"
printf '{"hook_event_name":"Stop","session_id":"stop-test","stop_hook_active":true}' > "$TMP/s2.json"
run_hook "$TMP/s2.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
[ "$ec" -eq 0 ] && ok "stop_hook_active short-circuits, so it cannot loop" || bad "it can loop (exit $ec)"
# A directive short enough to fit the limit this copy now carries. Section 4 lowered the copy-s
# baseline to 500 B on purpose, so DIRECTIVES_OK (900 B) is NOT clean here -- reusing it asserted
# silence over a file the gate was right to complain about.
printf '## Working directives\n- a short directive, well inside any limit\n' > "$C/CLAUDE.md"
printf '{"hook_event_name":"Stop","session_id":"stop-clean"}' > "$TMP/s3.json"
run_hook "$TMP/s3.json" "$C/hooks/context-entry-size-gate.mjs"; ec=$?
[ "$ec" -eq 0 ] && ok "a clean tree is silent at Stop" || bad "a clean tree reported at Stop (exit $ec)"

# ---- 7. nothing tracked was touched ----------------------------------------------------------
GUARDED_AFTER="$(guarded_digest)"
if [ "$GUARDED_AFTER" = "$GUARDED_BEFORE" ]; then
  ok "the guarded files and the baseline are unchanged by this suite"
else
  bad "this suite modified a tracked file"
  printf '%s\n' "$GUARDED_BEFORE" | diff - <(printf '%s\n' "$GUARDED_AFTER") | sed 's/^/    /'
fi

printf '%s\n' "----"
if [ "$fails" -gt 0 ]; then printf '%s assertion group(s) failed\n' "$fails"; exit 1; fi
printf 'all assertions passed\n'
