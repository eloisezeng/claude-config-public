#!/usr/bin/env bash
# The global-memory index must REACH CONTEXT whole, not merely be printed whole.
#
# Measured 2026-11-19 (lane global-memory-index-does-not-reach-context): the hook printed
# all 303 entries in 25,002 bytes, the harness judged that too large for a hook output,
# saved it to a file and injected a 2,048-byte preview holding 35 of them (11.6%). Every
# guard on the hook's own output read green, because each one measured the PRODUCER.
# This suite measures the property the session depends on:
#
#   1. completeness  every entry of MEMORY.md appears in exactly one part, by identity
#                    (the .md file a Read would open), both directions, on the LIVE index
#   2. size          every part, as printed, is under the per-part ceiling in BYTES and
#                    under the harness's inline limit in CHARACTERS
#   3. growth        303 -> 500 -> 700 entries stay complete and under the ceiling;
#                    past capacity the notice NAMES the exact number not loaded
#   4. interface     bare == --part=1, --all == the concatenation, empty past the last part
#   5. registration  every settings file and a real install register parts 1..N, N read
#                    from the hook, so no part can be laid out and never injected
#
# Run against BOTH runtimes where node exists; tests/inject-budget-parity.test.sh pins
# their output byte-identical.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
SH="$REPO/inject-global-memory.sh"
MJS="$REPO/inject-global-memory.mjs"
fail=0
ok()  { echo "  ok: $1"; }
bad() { echo "FAIL: $1"; fail=1; }

# The harness's inline limit is an EXTERNAL fact, so it is written here as the measurement
# it is and NOT read from the hook: a test that read the limit from its subject would pass
# for any limit the subject chose. Source: the transcripts on 2026-11-19 -- the largest
# hook output ever inlined was 9,971 chars, the smallest ever replaced 10,045.
HARNESS_INLINE_CHARS=10000
PARTS="$(sed -n 's/^parts=\([1-9]\)$/\1/p' "$SH")"
PART_BYTES="$(sed -n 's/^part_bytes=\([0-9][0-9]*\)$/\1/p' "$SH")"
[ -n "$PARTS" ] && [ -n "$PART_BYTES" ] || { echo "FAIL: no ^parts=/^part_bytes= line in $SH"; exit 1; }
[ "$PART_BYTES" -lt "$HARNESS_INLINE_CHARS" ] || bad "part_bytes=$PART_BYTES is not under the harness limit $HARNESS_INLINE_CHARS"

runtimes=("bash $SH")
if command -v node >/dev/null 2>&1; then runtimes+=("node $MJS"); else echo "  SKIP: node not on PATH -- the .mjs runtime is unchecked here"; fi

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

# Identity of an index line: the file a Read would open. `- [Title](slug.md) — …` names
# slug.md; the compacted `- slug — …` and a bare `- slug` name slug.md. Anything after
# the first space of the name is hook prose, which the hook may cut.
ids() { # stdin: index or injected text -> one identity per entry line, sorted
  sed -n 's/^- //p' | while IFS= read -r l; do
    case "$l" in
      \[*\]\(*.md\)*) l="${l#*](}"; printf '%s\n' "${l%%.md)*}.md" ;;
      *)              printf '%s.md\n' "${l%% *}" ;;
    esac
  done | LC_ALL=C sort
}
strip_comments() { sed -E 's/<!--.*-->//g' "$1" | sed '/<!--/,/-->/d'; }

# check_dir DIR LABEL [expect=complete|truncated]
check_dir() {
  local d="$1" label="$2" expect="${3:-complete}" rt p out all want got bytes chars n nparts listed src dropped
  for rt in "${runtimes[@]}"; do
    all="$(CLAUDE_GLOBAL_MEMORY_DIR="$d" $rt --all)"
    nparts=0
    : > "$tmp/concat"
    for ((p = 1; p <= 9; p++)); do
      out="$(CLAUDE_GLOBAL_MEMORY_DIR="$d" $rt --part=$p; printf x)"; out="${out%x}"
      [ -z "$out" ] && continue
      if [ "$p" -gt "$PARTS" ]; then bad "[$label/$rt] part $p printed output but only $PARTS are registered"; fi
      nparts=$p
      printf '%s' "$out" >> "$tmp/concat"
      bytes="$(printf '%s' "$out" | wc -c | tr -d ' ')"
      chars="$(printf '%s' "$out" | LC_ALL=en_US.UTF-8 wc -m | tr -d ' ')"
      [ "$bytes" -le "$PART_BYTES" ] || bad "[$label/$rt] part $p is $bytes bytes (ceiling $PART_BYTES)"
      [ "$chars" -lt "$HARNESS_INLINE_CHARS" ] || bad "[$label/$rt] part $p is $chars chars (harness inlines < $HARNESS_INLINE_CHARS)"
      printf '%s' "$out" | iconv -f UTF-8 -t UTF-8 >/dev/null 2>&1 || bad "[$label/$rt] part $p is not valid UTF-8 (a cut split a character)"
      case "$out" in "# Global memory (cross-project), part $p of "*" — bodies at $d/<name>.md"*) ;;
        *) bad "[$label/$rt] part $p does not open with its own self-describing header" ;; esac
    done
    [ "$all" = "$(cat "$tmp/concat")" ] || bad "[$label/$rt] --all differs from the concatenation of its parts"
    [ "$(CLAUDE_GLOBAL_MEMORY_DIR="$d" $rt)" = "$(CLAUDE_GLOBAL_MEMORY_DIR="$d" $rt --part=1)" ] \
      || bad "[$label/$rt] the bare command is not part 1 (it is the original registration)"
    # every part header agrees on P, and P is the number of non-empty parts
    n="$(printf '%s\n' "$all" | grep -c "^# Global memory (cross-project), part [0-9] of $nparts — ")"
    [ "$n" = "$nparts" ] || bad "[$label/$rt] $n headers name 'of $nparts' across $nparts parts"

    want="$(strip_comments "$d/MEMORY.md" | ids)"; got="$(printf '%s\n' "$all" | ids)"
    src="$(printf '%s\n' "$want" | grep -c .)"; listed="$(printf '%s\n' "$got" | grep -c .)"
    if [ "$expect" = complete ]; then
      if [ "$want" = "$got" ]; then ok "[$label/$rt] all $src entries reach context, in $nparts part(s)"
      else
        bad "[$label/$rt] injected set != index set ($listed of $src):"
        diff <(printf '%s\n' "$want") <(printf '%s\n' "$got") | head -6 | sed 's/^/        /'
      fi
      case "$all" in *"… (all $src memories are listed in $nparts part"*) ;;
        *) bad "[$label/$rt] the closing notice does not state 'all $src memories are listed in $nparts part(s)'" ;; esac
    else
      # Truncated: what IS listed must be a subset, and the notice must name the exact gap.
      [ -z "$(comm -13 <(printf '%s\n' "$want") <(printf '%s\n' "$got"))" ] || bad "[$label/$rt] injected an entry the index does not have"
      dropped=$(( src - listed ))
      [ "$dropped" -gt 0 ] || bad "[$label/$rt] expected an overflow but all $src fit -- this case proves nothing"
      case "$all" in *"TRUNCATED: $dropped of $src memories are NOT loaded"*) ok "[$label/$rt] overflow names its exact count ($dropped of $src)" ;;
        *) bad "[$label/$rt] notice does not name 'TRUNCATED: $dropped of $src': $(printf '%s\n' "$all" | tail -1)" ;; esac
      [ "$nparts" = "$PARTS" ] || bad "[$label/$rt] overflowed while using $nparts of $PARTS parts"
    fi
  done
}

# ---- 1. the LIVE index -------------------------------------------------------------
live="$REPO/memories/global"
if [ -f "$live/MEMORY.md" ]; then
  check_dir "$live" live
  # ...and under the minimal environment the harness may give a hook (no locale, no nvm)
  out="$(env -i PATH=/usr/bin:/bin HOME="$HOME" CLAUDE_GLOBAL_MEMORY_DIR="$live" /bin/bash "$SH" --all)"
  [ "$(printf '%s\n' "$out" | ids)" = "$(strip_comments "$live/MEMORY.md" | ids)" ] \
    && ok "[live/env -i] complete under /bin/bash with no locale" || bad "[live/env -i] incomplete under /bin/bash with no locale"
  [ "$out" = "$(CLAUDE_GLOBAL_MEMORY_DIR="$live" bash "$SH" --all)" ] || bad "[live/env -i] output depends on the caller's locale"
fi

# ---- 2/3. growth: a synthetic index shaped like the 2026-11-19 live mix -----------
# 44-char mean slugs, one entry in three in title form (`[Title](slug.md)`, ~twice as
# long), hooks of ~200 chars with an em dash -- so the per-entry cost matches production.
synth() { # $1 = dir, $2 = entries
  mkdir -p "$1"
  awk -v n="$2" 'BEGIN {
    printf "<!-- scaffold comment, never injected -->\n"
    for (i = 0; i < n; i++) {
      s = sprintf("a-synthetic-lesson-%04d-names-a-rule-in-full-xx", i)
      h = "a hook sentence — long enough that a budget must cut it, describing the rule and the measurement behind it in the detail a real index line carries today, and then some"
      if (i % 3 == 0) printf "- [A synthetic lesson %04d names a rule in full](%s.md) — %s\n", i, s, h
      else            printf "- [%s](%s.md) — %s\n", s, s, h
    }
  }' > "$1/MEMORY.md"
}
for n in 303 500 700; do synth "$tmp/g$n" "$n"; check_dir "$tmp/g$n" "growth-$n"; done
synth "$tmp/g1500" 1500; check_dir "$tmp/g1500" "overflow-1500" truncated

# ---- multi-byte text near every cut: no split character, bytes under the ceiling ----
mkdir -p "$tmp/mb"
awk 'BEGIN { for (i = 0; i < 400; i++) printf "- [m%03d](m%03d.md) — ünïcödé — em—dash… 🚀 日本語テキスト ünïcödé ünïcödé ünïcödé ünïcödé ünïcödé ünïcödé\n", i, i }' > "$tmp/mb/MEMORY.md"
check_dir "$tmp/mb" multibyte

# ---- an em dash INSIDE a link's title: the hook begins after the LINK, never at the
# first em dash. The synth mix above has title-form entries, but none with an em dash
# inside the title, so no synthetic case above can reach this -- the LIVE index could,
# and did: on 2026-11-20 entry 325 injected as `- [An inherited prediction names a
# population`, its `](an-inherited-prediction-names-a-population-count-it.md)` cut
# away, so that memory's file NAME reached no session at all. A hook cap may cut
# PROSE; it may never cut a NAME, because cut prose is recoverable from the index and
# a cut name is not.
mkdir -p "$tmp/dash"
awk 'BEGIN {
  for (i = 0; i < 400; i++) {
    s = sprintf("a-title-carrying-an-em-dash-inside-it-%04d-names-a-rule", i)
    h = "a hook sentence \342\200\224 long enough that the budget must cut it, carrying the measurement a real index line carries today, and then some more words"
    if (i % 3 == 0) printf "- [A title carrying an em dash \342\200\224 inside it %04d](%s.md) \342\200\224 %s\n", i, s, h
    else            printf "- [%s](%s.md) \342\200\224 %s\n", s, s, h
  }
}' > "$tmp/dash/MEMORY.md"
check_dir "$tmp/dash" em-dash-in-title
# ...and the property directly, not only through the id sets: a cut inside a link
# leaves a line that opens `- [` and never closes the bracket.
for rt in "${runtimes[@]}"; do
  out="$(CLAUDE_GLOBAL_MEMORY_DIR="$tmp/dash" $rt --all)"
  n_cut="$(printf '%s\n' "$out" | grep -c -E '^- \[[^]]*$' || true)"
  if [ "$n_cut" = 0 ]; then ok "[em-dash-in-title/$rt] no injected entry was cut inside its link"
  else bad "[em-dash-in-title/$rt] $n_cut injected entries were cut inside their link, losing the memory's file name"; fi
done

# ---- interface edges ----------------------------------------------------------------
for rt in "${runtimes[@]}"; do
  out="$(CLAUDE_GLOBAL_MEMORY_DIR="$tmp/g303" $rt --part=9)"
  [ -z "$out" ] || bad "[$rt] a part past the last printed output"
  out="$(CLAUDE_GLOBAL_MEMORY_DIR="$tmp/g303" $rt --bogus)"; rc=$?
  [ "$rc" = 0 ] || bad "[$rt] an unknown argument exited $rc (a SessionStart hook must exit 0)"
  case "$out" in *"unknown argument --bogus"*) ok "[$rt] a misregistered hook says so in context instead of injecting nothing silently" ;;
    *) bad "[$rt] an unknown argument printed: $out" ;; esac
done

# ---- 5. registration: every settings file, and the real installer -----------------
want_cmds() { local k; printf '%s\n' "$1"; for ((k = 2; k <= PARTS; k++)); do printf '%s --part=%s\n' "$1" "$k"; done; }
inject_cmds() { jq -r '.hooks.SessionStart[]?.hooks[]? | select((.command? // "") | test("inject-global-memory")) | .command' "$1"; }
reg_ok() { # $1 settings file, $2 part-1 command; for the windows file the part arg sits inside the -Command quote
  local got want
  got="$(inject_cmds "$1")"
  case "$2" in
    powershell*) want="$(want_cmds "${2%\"}" | sed '1s/$/"/; 2,$s/$/"/')" ;;
    *)           want="$(want_cmds "$2")" ;;
  esac
  [ "$got" = "$want" ]
}
# Part 1 is read from each file (its first inject command): WHERE it points is
# tests/settings-portable-paths.test.sh's subject; this one checks that parts 2..N follow it.
for f in settings.json settings.linux.json settings.windows.json; do
  c1="$(inject_cmds "$REPO/$f" | head -1)"
  [ -n "$c1" ] || { bad "$f registers no inject hook at all"; continue; }
  if reg_ok "$REPO/$f" "$c1"; then ok "$f registers exactly parts 1..$PARTS"
  else bad "$f does not register exactly parts 1..$PARTS:"; inject_cmds "$REPO/$f" | sed 's/^/        /'; fi
  # Control: the same check must REFUSE a file missing its last part.
  jq --arg c "$c1" '.hooks.SessionStart |= map(select(any(.hooks[]?; (.command? // "") | endswith("--part='"$PARTS"'") or endswith("--part='"$PARTS"'\"")) | not))' \
    "$REPO/$f" > "$tmp/ctl.json"
  if reg_ok "$tmp/ctl.json" "$c1"; then bad "$f control: a file missing part $PARTS still passed -- the check proves nothing"; fi
done

# The real installer, from a copy outside the canonical path, into a throwaway HOME:
# parts 1..N must each be appended exactly once, and a second install must add nothing.
h="$tmp/home"; mkdir -p "$h/elsewhere"; cp -R "$REPO/." "$h/elsewhere/repo/" 2>/dev/null; rm -rf "$h/elsewhere/repo/.git"
# The part-1 command the installer will write, from its own encoder rather than restated.
c1="$(HOME="$h" bash -c 'source "$1/install.sh" --source-only; portable_hook_cmd "$1"' _ "$h/elsewhere/repo")"
if ( HOME="$h" SKIP_WATCHER=1 SKIP_OPENSUPERWHISPER=1 bash "$h/elsewhere/repo/install.sh" "$h/.claude" ) >"$tmp/inst.log" 2>&1; then
  src="$h/.claude/settings.json"
  mine="$(inject_cmds "$src" | grep -F "$c1" || true)"
  [ "$mine" = "$(want_cmds "$c1")" ] && ok "install.sh appends parts 1..$PARTS for a non-canonical repo" \
    || { bad "install.sh did not install exactly parts 1..$PARTS:"; printf '%s\n' "$mine" | sed 's/^/        /'; }
  before="$(inject_cmds "$src" | wc -l)"
  ( HOME="$h" SKIP_WATCHER=1 SKIP_OPENSUPERWHISPER=1 bash "$h/elsewhere/repo/install.sh" "$h/.claude" ) >/dev/null 2>&1
  [ "$(inject_cmds "$src" | wc -l)" = "$before" ] && ok "a second install adds no part" || bad "a second install duplicated a part"
else
  bad "install.sh exited non-zero:"; tail -5 "$tmp/inst.log" | sed 's/^/        /'
fi

[ "$fail" = 0 ] && echo "PASS: inject-global-memory-parts" || exit 1
