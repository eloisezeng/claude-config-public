#!/usr/bin/env bash
# SessionStart hook: print the global (cross-project) memory index to stdout so
# it loads into the model's context in EVERY project. Plain stdout; always exit 0.
#
# Implemented in bash (not node) on purpose: Claude Code runs hooks with a minimal
# PATH, where `node` (nvm) does NOT resolve but `bash` (in /bin) always does. A
# node-based hook silently produced no output. The .mjs sibling stays for Windows.
#
# USAGE
#   inject-global-memory.sh            part 1 of the index (the original registration)
#   inject-global-memory.sh --part=N   part N; prints NOTHING when the index has fewer parts
#   inject-global-memory.sh --all      every part, concatenated (bin/context-budget.py, tests)
#
# WHY PARTS. The harness inlines a hook's output only while it is under 10,000
# characters; anything larger is saved to a file and the model receives a 2,048-byte
# PREVIEW instead. Measured 2026-11-19 from the transcripts: the largest hook output
# ever inlined was 9,971 chars and the smallest ever replaced was 10,045. At 303
# entries this hook printed 25,002 bytes and the session received 35 of the 303
# entries (11.6%) -- while every guard on this script's own output read green.
# The bare SLUGS alone are ~13,400 bytes, so no single output under the limit can
# carry every full name. So the index is laid out ONCE (deterministically, from the
# same file) into up to $parts parts of at most $part_bytes bytes each, and
# settings.json registers one hook per part. Every part is self-describing (its
# header names the store and "part i of P"), because parallel hooks may arrive in
# any order. tests/inject-global-memory-parts.test.sh pins completeness, the
# per-part ceiling, growth past 303 entries, and that every settings file registers
# exactly parts 1..$parts.
set -u

mode=part; part=1
for a in "$@"; do
  case "$a" in
    --all) mode=all ;;
    --part=[1-9]) part="${a#--part=}" ;;
    *) printf '# Global memory: unknown argument %s -- nothing injected (fix the SessionStart hook command)\n' "$a"; exit 0 ;;
  esac
done

# Character-wise slicing needs a UTF-8 locale. The harness happens to provide one,
# but `env -i` (and some launchers) do not, and in the C locale `${h:0:n}` slices
# BYTES and can split an em dash into invalid UTF-8. Byte COUNTS are taken
# separately, under LC_ALL=C, in blen().
for _l in C.UTF-8 en_US.UTF-8; do
  LC_ALL="$_l" 2>/dev/null; _probe='—'; [ "${#_probe}" = 1 ] && break
done
blen() { local LC_ALL=C; _n=${#1}; }

if [ -n "${CLAUDE_GLOBAL_MEMORY_DIR:-}" ]; then
  dir="$CLAUDE_GLOBAL_MEMORY_DIR"
else
  dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/memories/global"
fi
idx="$dir/MEMORY.md"
[ -f "$idx" ] || exit 0

# Strip HTML comments, then blank lines. Two passes: first single-line
# `<!-- ... -->` (sed ranges can't close on the same line), then multi-line blocks.
# Compact the index entries: `- [slug](slug.md) — hook` -> `- slug — hook`.
# The slug appears TWICE in the markdown form, and the header line below already
# tells the reader that bodies live at <dir>/<name>.md — so the link is pure
# duplication, ~42 chars of it per entry. Dropping it is LOSSLESS (the slug, which
# is what a Read needs, survives) and buys entries that the budget below would
# otherwise truncate away. The rewrite only fires when the link text and the
# filename match, so any hand-written link pointing elsewhere is left alone.
# Measured 2026-09-02: 5,166 chars recovered across 123 entries.
# NOTE: done in awk, not sed. BSD sed's -E is POSIX ERE, which has no
# backreferences in the PATTERN, so the obvious `\[([a-z-]+)\]\(\1\.md\)` never
# matches on macOS and fails SILENTLY (measured: zero chars recovered, no error).
compact='
{
  if ($0 ~ /^- \[[A-Za-z0-9._-]+\]\([A-Za-z0-9._-]+\.md\)/) {
    t = substr($0, 4)
    slug = substr(t, 1, index(t, "]") - 1)
    rest = substr(t, index(t, "]") + 1)
    fn = substr(rest, 2, index(rest, ")") - 2)
    if (fn == slug ".md") $0 = "- " slug substr(rest, index(rest, ")") + 1)
  }
  print
}'
body="$(sed -E 's/<!--.*-->//g' "$idx" | sed '/<!--/,/-->/d' | sed '/^[[:space:]]*$/d' \
  | awk "$compact")"
[ -n "$body" ] || exit 0

# Breadcrumb so firing is verifiable — the injected text itself is invisible to
# the user (it goes into the model's context, not the terminal). Overwrites.
if [ "$mode" = all ] || [ "$part" = 1 ]; then
  { echo "$(date '+%Y-%m-%d %H:%M:%S') inject-global-memory fired (${#body} body chars)"; } \
    > "${TMPDIR:-/tmp}/claude-global-memory-inject.log" 2>/dev/null || true
fi

# BUDGET: keep equal to `const BUDGET` in inject-global-memory.mjs — same knob, two
# runtimes (bash here, node on Windows); tests/inject-budget-parity.test.sh pins the
# equality, and the same for `parts`/`PARTS` and `part_bytes`/`PART_BYTES`.
# History: 8000 -> 12000 on the user's word (2026-08-19); 12000 -> 20000 on 2026-09-02
# (the cap abbreviates HOOKS rather than dropping memories, and 12000 squeezed each
# hook to ~50 chars); 20000 -> 24000 on 2026-11-18 (at 295 entries bare slugs
# overflowed and 204 of 295 memories reached no session). Re-run
# bin/context-budget.py --report before moving it again.
# Since 2026-11-19 the budget is counted in BYTES of entry lines summed over every
# part (it used to be characters of one output), and it is a COST knob only: it
# decides how much hook prose survives. It never decides whether a memory is
# listed -- when even bare slugs exceed it, every slug is still listed (hooks at 0)
# for as long as the parts can hold them.
budget=24000
# PARTS: how many hook registrations exist. settings.json, settings.linux.json and
# settings.windows.json each register --part=1..$parts (part 1 as the bare command),
# and install.sh reads this line to install them. Capacity: $parts x ~8,560 bytes,
# i.e. ~750 entries at the 2026-11-19 mix (68 bytes an entry; 4 parts held ~500).
# Past that, entries are dropped and the notice names the count -- raise this AND
# register the new part (tests/inject-global-memory-parts.test.sh checks both).
parts=6
# PART_BYTES: ceiling on one part's whole output, in bytes (header, entries and
# notice). Bytes >= chars, so this is conservative whichever unit the harness
# counts; 9000 keeps a 10% margin under the 10,000-char inline limit.
part_bytes=9000
min_hook=16
reserve=200

header_for() { # $1 = part number, $2 = number of parts -> _hdr
  _hdr="# Global memory (cross-project), part $1 of $2 — bodies at $dir/<name>.md, unfold with Read; project-local memory overrides these defaults"
}
header_for "$parts" "$parts"; blen "$_hdr"
# Room for entry lines in one part: the header and its blank line, then the notice
# reserve (any part may turn out to be the last one, which carries the notice).
cap_bytes=$(( part_bytes - _n - 2 - reserve - 1 ))

prefixes=(); hooks=(); maxhook=0; total_n=0
while IFS= read -r line; do
  # Where the hook starts. For a link-form entry it is the first " — " AFTER the
  # link's closing paren: an em dash inside the link TEXT belongs to the memory's
  # NAME, and splitting there puts `](slug.md)` inside the hook, where the cap below
  # cuts it off -- so that memory's file name reaches no session at all. Measured
  # 2026-11-20: live entry 325 injected as `- [An inherited prediction names a
  # population`. A cap may cut PROSE, which the index still holds; it may never cut a
  # NAME. Keep in step with the same split in inject-global-memory.mjs.
  case "$line" in
    "- ["*"]("*")"*)
      _lnk="${line%%)*})"; _rst="${line#*)}"
      case "$_rst" in
        *" — "*) p="$_lnk${_rst%%" — "*} — "; h="${_rst#*" — "}" ;;
        *)       p="$line";                 h="" ;;
      esac ;;
    *" — "*) p="${line%%" — "*} — "; h="${line#*" — "}" ;;
    *)       p="$line";             h="" ;;
  esac
  prefixes+=("$p"); hooks+=("$h")
  [ "${#h}" -gt "$maxhook" ] && maxhook=${#h}
  case "$line" in "- "*) total_n=$(( total_n + 1 )) ;; esac
done <<< "$body"
nrows=${#prefixes[@]}

# The line for row $1 with every hook capped at $2 characters -> _line.
cut_line() {
  local p="${prefixes[$1]}" h="${hooks[$1]}"
  if [ "${#h}" -gt "$2" ]; then
    if [ "$2" -ge 1 ]; then h="${h:0:$(( $2 - 1 ))}…"; else h=""; p="${p%" — "}"; fi
  fi
  _line="$p$h"
}

# Lay every row out at hook cap $1, next-fit into parts of $cap_bytes.
# -> L_total (entry bytes, newlines included), L_parts, L_maxline.
# Next-fit in a fixed order is monotone in the line sizes, and every line size is
# monotone in the cap, so "fits" is monotone in the cap and a binary search is sound.
layout() {
  local i=0 used=0 b
  L_total=0; L_parts=1; L_maxline=0
  while [ "$i" -lt "$nrows" ]; do
    cut_line "$i" "$1"; blen "$_line"; b=$(( _n + 1 ))
    L_total=$(( L_total + b ))
    [ "$b" -gt "$L_maxline" ] && L_maxline=$b
    if [ "$used" -gt 0 ] && [ $(( used + b )) -gt "$cap_bytes" ]; then
      L_parts=$(( L_parts + 1 )); used=0
    fi
    used=$(( used + b ))
    i=$(( i + 1 ))
  done
}
fits() { # $1 = cap -> exit 0 when every part is within its ceiling and the budget holds
  layout "$1"
  [ "$L_parts" -le "$parts" ] && [ "$L_maxline" -le "$cap_bytes" ] && [ "$L_total" -le "$budget" ]
}

# Largest hook cap that fits. Binary search, not a scan: this runs on every
# session start, once per registered part. ~9 passes over the index.
if fits "$maxhook"; then
  cap=$maxhook
else
  lo=0; hi=$maxhook
  while [ "$lo" -lt "$hi" ]; do
    mid=$(( (lo + hi + 1) / 2 ))
    if fits "$mid"; then lo=$mid; else hi=$(( mid - 1 )); fi
  done
  cap=$lo   # 0 when even bare slugs exceed the budget: every slug still listed
fi
# A hook cut below $min_hook chars is a fragment ("`imp…", "a de…") that names
# nothing and still costs its separator and ellipsis: at 303 entries a 5-char cap
# spent ~3,300 bytes on 303 such fragments. Below the floor, list bare names only.
[ "$cap" -lt "$maxhook" ] && [ "$cap" -lt "$min_hook" ] && cap=0

# Final layout at that cap: assign each line to a part; drop only what no part can hold.
texts=(); owner=(); nab=0; lost=0; dropped=0; i=0; cur=1; used=0
while [ "$i" -lt "$nrows" ]; do
  cut_line "$i" "$cap"; blen "$_line"; b=$(( _n + 1 ))
  h="${hooks[$i]}"
  if [ "${#h}" -gt "$cap" ]; then nab=$(( nab + 1 )); lost=$(( lost + ${#h} - cap )); fi
  if [ "$used" -gt 0 ] && [ $(( used + b )) -gt "$cap_bytes" ]; then cur=$(( cur + 1 )); used=0; fi
  if [ "$cur" -gt "$parts" ] || [ "$b" -gt "$cap_bytes" ]; then
    case "$_line" in "- "*) dropped=$(( dropped + 1 )) ;; esac
    owner+=(0)
  else
    owner+=("$cur"); used=$(( used + b ))
  fi
  texts+=("$_line")
  i=$(( i + 1 ))
done
nparts=$cur; [ "$nparts" -gt "$parts" ] && nparts=$parts

[ "$nparts" = 1 ] && pw=part || pw=parts
if [ "$dropped" -gt 0 ]; then
  notice="… (TRUNCATED: $dropped of $total_n memories are NOT loaded — read $idx in full; raise parts= in inject-global-memory.sh and register the new part)"
  blen "$notice"; [ "$_n" -le "$reserve" ] || notice="… (TRUNCATED: $dropped of $total_n memories are NOT loaded)"
elif [ "$nab" -gt 0 ]; then
  # Both forms carry the same phrase "$nab hooks abbreviated to $cap chars", so a
  # test (and a reader) can key on one string whichever fired, and BOTH carry
  # "$lost chars cut": bin/context-budget.py's index_hook_chars_lost parses it, and
  # a short form without it once made the bill read ZERO while 71 of 116 hooks were
  # being cut. A cap must NAME the count it discarded on every path that can fire.
  notice="… (all $total_n memories are listed in $nparts $pw; $nab hooks abbreviated to $cap chars, $lost chars cut — read $idx for the full line)"
  blen "$notice"; [ "$_n" -le "$reserve" ] || notice="… (all $total_n memories are listed in $nparts $pw; $nab hooks abbreviated to $cap chars, $lost chars cut)"
else
  notice="… (all $total_n memories are listed in $nparts $pw)"
fi

emit_part() { # $1 = part number
  local k=0 out
  header_for "$1" "$nparts"
  out="$_hdr"$'\n\n'
  while [ "$k" -lt "$nrows" ]; do
    [ "${owner[$k]}" = "$1" ] && out="$out${texts[$k]}"$'\n'
    k=$(( k + 1 ))
  done
  [ "$1" = "$nparts" ] && out="$out$notice"$'\n'
  printf '%s' "$out"
}

if [ "$mode" = all ]; then
  p=1; while [ "$p" -le "$nparts" ]; do emit_part "$p"; p=$(( p + 1 )); done
elif [ "$part" -le "$nparts" ]; then
  emit_part "$part"
fi
exit 0
