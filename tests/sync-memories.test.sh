#!/usr/bin/env bash
set -u
ORIG="$(cd "$(dirname "$0")/.." && pwd)/sync-memories.sh"
fail=0
assert_true()  { eval "$1" && return; echo "FAIL: $2"; fail=1; }
assert_false() { eval "$1" && { echo "FAIL: $2"; fail=1; }; return 0; }

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"
mkdir -p "$tmp/dotfiles/claude/memories"

# Run a COPY placed inside the sandbox, never the repo script in place. sync-memories.sh derives its
# repo from its own location (as sync.sh / install.sh / inject-global-memory.* all do), so invoking
# the real file with a fake $HOME would aim its writes at the LIVE memory store -- measured
# 2026-09-01, exactly that put a 47-byte test fixture into memories/global/ and autosync committed
# it. The old hardcoded REPO="$HOME/dotfiles/claude" made this test look hermetic when its isolation
# was actually coming from the bug it was meant to be independent of.
SRC="$tmp/dotfiles/claude/sync-memories.sh"
cp "$ORIG" "$SRC"
proj="$tmp/.claude1/projects/-Some-Proj/memory"
mkdir -p "$proj"
printf -- '---\nname: g\nmetadata:\n  scope: global\n---\nbody\n' > "$proj/g.md"
printf -- '---\nname: loc\n---\nlocal body\n' > "$proj/loc.md"

err="$(bash "$SRC" 2>&1 1>/dev/null)"

# global memory moved to FLAT global store, original removed, no silo path
assert_true  '[ -f "$tmp/dotfiles/claude/memories/global/g.md" ]' "g.md not in flat global store"
assert_false '[ -e "$proj/g.md" ]' "project g.md should be removed (no symlink-back)"
assert_false '[ -e "$tmp/dotfiles/claude/memories/claude1/-Some-Proj/g.md" ]' "must not use silo path"
# untagged memory untouched
assert_true  '[ -f "$proj/loc.md" ] && [ ! -L "$proj/loc.md" ]' "local memory must stay put"
# promotion INDEXES the body it moves (no project line here, so the pointer is built from the
# front matter's name), so nothing is left for the UNINDEXED warning to report
gidx="$tmp/dotfiles/claude/memories/global/MEMORY.md"
assert_true  'grep -qxF -- "- [g](g.md) — g" "$gidx"' "promotion must append a global index line built from the front matter"
assert_false 'printf "%s" "$err" | grep -q "UNINDEXED global/g.md"' "a promoted body must not be left unindexed"

# conflict: differing content already at destination -> skip, keep nothing duplicated
mkdir -p "$tmp/.claude1/projects/-Other/memory"
printf -- '---\nname: g\nmetadata:\n  scope: global\n---\nDIFFERENT\n' > "$tmp/.claude1/projects/-Other/memory/g.md"
bash "$SRC"
assert_true '[ "$(cat "$tmp/dotfiles/claude/memories/global/g.md" | tail -1)" = "body" ]' "conflict must not overwrite"

# frontmatter-scoped: a body that merely mentions "scope: global" must NOT be promoted
mkdir -p "$tmp/.claude1/projects/-Body/memory"
printf -- '---\nname: bod\n---\nexample line: scope: global\n' > "$tmp/.claude1/projects/-Body/memory/bod.md"
bash "$SRC" >/dev/null 2>&1
assert_true  '[ -f "$tmp/.claude1/projects/-Body/memory/bod.md" ]' "body-only scope:global must stay local"
assert_false '[ -e "$tmp/dotfiles/claude/memories/global/bod.md" ]' "body-only scope:global must NOT be promoted"

# malformed: opening --- but NO closing --- (unclosed frontmatter) must stay local
mkdir -p "$tmp/.claude1/projects/-NoClose/memory"
printf -- '---\nname: nc\nscope: global\n' > "$tmp/.claude1/projects/-NoClose/memory/nc.md"
bash "$SRC" >/dev/null 2>&1
assert_true  '[ -f "$tmp/.claude1/projects/-NoClose/memory/nc.md" ]' "unclosed-frontmatter must stay local"
assert_false '[ -e "$tmp/dotfiles/claude/memories/global/nc.md" ]' "unclosed-frontmatter must NOT be promoted"

# dedupe branch must ALSO warn UNINDEXED (identical body already in store, no pointer)
mkdir -p "$tmp/.claude1/projects/-Dup/memory"
printf -- '---\nname: g\nmetadata:\n  scope: global\n---\nbody\n' > "$tmp/.claude1/projects/-Dup/memory/g.md"
err2="$(bash "$SRC" 2>&1 1>/dev/null)"
assert_false '[ -e "$tmp/.claude1/projects/-Dup/memory/g.md" ]' "identical dup dropped locally"
assert_false 'printf "%s" "$err2" | grep -q "UNINDEXED global/g.md"' "dedupe of an indexed body must not warn"
assert_true  '[ "$(grep -cF "(g.md)" "$gidx")" = 1 ]' "dedupe must not append a second pointer"

# --- the index line MOVES with the body ---------------------------------------
# Measured 2026-11-20: promotion moved bodies and left their project index lines naming nothing.
mv_proj="$tmp/.claude1/projects/-Moves/memory"
mkdir -p "$mv_proj"
printf -- '---\nname: mover\ndescription: "quoted desc"\nscope: global\n---\nbody\n' > "$mv_proj/mover.md"
printf -- '---\nname: stay\n---\nlocal\n' > "$mv_proj/stay.md"
printf -- '- [Stay](stay.md) — local one\n- [Mover title](mover.md) — the project line, verbatim\n- [Other](other.md) — x\n' > "$mv_proj/MEMORY.md"
bash "$SRC" >/dev/null 2>&1
assert_true  'grep -qxF -- "- [Mover title](mover.md) — the project line, verbatim" "$gidx"' "the project index line must move VERBATIM into the global index"
assert_false 'grep -qF "(mover.md)" "$mv_proj/MEMORY.md"' "the moved line must leave the project index"
assert_true  '[ "$(grep -c . "$mv_proj/MEMORY.md")" = 2 ] && grep -qF "(stay.md)" "$mv_proj/MEMORY.md" && grep -qF "(other.md)" "$mv_proj/MEMORY.md"' "every other project index line must survive"
assert_false 'grep -q "quoted desc" "$gidx"' "a project line, when present, wins over the front-matter description"

# no project line: the pointer is built from the DESCRIPTION, unquoted
d_proj="$tmp/.claude1/projects/-Desc/memory"
mkdir -p "$d_proj"
printf -- '---\nname: dd\ndescription: "a described rule"\nscope: global\n---\nbody\n' > "$d_proj/dd.md"
bash "$SRC" >/dev/null 2>&1
assert_true  'grep -qxF -- "- [dd](dd.md) — a described rule" "$gidx"' "with no project line the pointer must use the unquoted description"

# a project index that is a SYMLINK stays a symlink, and the edit lands in its target
l_proj="$tmp/.claude1/projects/-Linked/memory"
mkdir -p "$l_proj" "$tmp/tracked"
printf -- '- [Keep](keep.md) — k\n- [L](ll.md) — l\n' > "$tmp/tracked/MEMORY.md"
ln -s "$tmp/tracked/MEMORY.md" "$l_proj/MEMORY.md"
printf -- '---\nname: ll\nscope: global\n---\nbody\n' > "$l_proj/ll.md"
bash "$SRC" >/dev/null 2>&1
assert_true  '[ -L "$l_proj/MEMORY.md" ]' "a symlinked project index must remain a symlink"
assert_false 'grep -qF "(ll.md)" "$tmp/tracked/MEMORY.md"' "the line must be removed from the link TARGET"
assert_true  'grep -qF "(keep.md)" "$tmp/tracked/MEMORY.md"' "the link target must keep its other lines"

# a failed temp file must leave the project index UNCHANGED, never truncated (`>` truncates first)
f_proj="$tmp/.claude1/projects/-NoTmp/memory"
mkdir -p "$f_proj"
printf -- '- [A](a.md) — a\n- [F](ff.md) — f\n' > "$f_proj/MEMORY.md"
printf -- '---\nname: ff\nscope: global\n---\nbody\n' > "$f_proj/ff.md"
before="$(cat "$f_proj/MEMORY.md")"
TMPDIR="$tmp/does-not-exist" bash "$SRC" >/dev/null 2>&1
assert_true  '[ "$(cat "$f_proj/MEMORY.md")" = "$before" ]' "a failed mktemp must leave the project index byte-identical"


# --- opt-in per-project backup -------------------------------------------------
# A project opts in by HAVING a tree at memories/<root>/<projectdir>/. Its local
# memories are then moved there and symlinked back. Projects with no tree stay
# local -- the "-Some-Proj" assertions above are that control, and they must keep
# passing for these cases to mean anything.
optin="$tmp/.claude1/projects/-OptIn/memory"
tree="$tmp/dotfiles/claude/memories/claude1/-OptIn"
mkdir -p "$optin" "$tree"
printf -- '---\nname: st\n---\nstate body\n' > "$optin/st.md"
printf -- '- [St](st.md) - hook\n' > "$optin/MEMORY.md"
bash "$SRC" >/dev/null 2>&1
assert_true  '[ -f "$tree/st.md" ]' "opted-in local memory must be backed up into the repo tree"
assert_true  '[ -L "$optin/st.md" ]' "opted-in local memory must be symlinked back"
assert_true  '[ "$(cat "$optin/st.md")" = "$(cat "$tree/st.md")" ]' "symlink must read the repo copy"
# the per-project INDEX travels too (it is the file the session actually loads)
assert_true  '[ -f "$tree/MEMORY.md" ] && [ -L "$optin/MEMORY.md" ]' "opted-in MEMORY.md must be backed up and linked"
# ...but a project MEMORY.md must NEVER reach the flat global store, even tagged global
# (promotion above legitimately CREATED the global index, so assert on its content, not existence)
assert_false 'grep -qF "(st.md)" "$gidx"' "project index must not clobber the global index"
assert_true  'grep -qF "(g.md)" "$gidx"' "the global index must still hold its own pointers"

# idempotent: a second run relinks rather than duplicating or failing
bash "$SRC" >/dev/null 2>&1
assert_true  '[ -L "$optin/st.md" ] && [ -f "$tree/st.md" ]' "second run must be idempotent"

# a MEMORY.md tagged scope: global still must not be promoted (guard, not the find)
mkdir -p "$tmp/.claude1/projects/-IdxG/memory" "$tmp/dotfiles/claude/memories/claude1/-IdxG"
printf -- '---\nname: MEMORY\nmetadata:\n  scope: global\n---\nindex\n' > "$tmp/.claude1/projects/-IdxG/memory/MEMORY.md"
bash "$SRC" >/dev/null 2>&1
assert_false 'grep -qxF "index" "$gidx"' "global-tagged MEMORY.md must not be promoted"
assert_false 'grep -qF "(MEMORY.md)" "$gidx"' "a project index must never be indexed as a global body"

# conflict: repo copy differs -> skip, leave the local file real and untouched
mkdir -p "$tmp/.claude1/projects/-Conf/memory" "$tmp/dotfiles/claude/memories/claude1/-Conf"
printf -- '---\nname: c\n---\nLOCAL\n' > "$tmp/.claude1/projects/-Conf/memory/c.md"
printf -- '---\nname: c\n---\nREPO\n' > "$tmp/dotfiles/claude/memories/claude1/-Conf/c.md"
bash "$SRC" >/dev/null 2>&1
assert_true  '[ -f "$tmp/.claude1/projects/-Conf/memory/c.md" ] && [ ! -L "$tmp/.claude1/projects/-Conf/memory/c.md" ]' "conflicting local memory must stay a real local file"
assert_true  '[ "$(tail -1 "$tmp/dotfiles/claude/memories/claude1/-Conf/c.md")" = "REPO" ]' "conflict must not overwrite the repo copy"

[ "$fail" = 0 ] && echo "PASS: sync-memories" || exit 1
