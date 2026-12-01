#!/usr/bin/env bash
# Tests for hooks/memory-store-audit.mjs. Every fixture lives under a temp dir; the hook is pointed
# at it through MEMORY_AUDIT_CONFIG_ROOTS and MEMORY_AUDIT_REPO, so no live store is read or written.
set -u
HOOK="$(cd "$(dirname "$0")" && pwd)/memory-store-audit.mjs"
fail=0
check() { if eval "$1"; then :; else echo "FAIL: $2"; echo "  output was: $out"; fail=1; fi; }

tmp0="$(mktemp -d)" || exit 1; tmp="$(cd "$tmp0" && pwd -P)" || exit 1; trap 'rm -rf "$tmp"' EXIT
repo="$tmp/Code/proj.x"            # the '.' must encode to '-' like the harness does
mkdir -p "$repo/.claude/memory"
git -C "$repo" init -q
printf -- '- [One](one.md) — one\n' > "$repo/.claude/memory/MEMORY.md"
printf -- '---\nname: one\n---\nbody\n' > "$repo/.claude/memory/one.md"
git -C "$repo" add -A && git -C "$repo" -c user.email=t@t -c user.name=t commit -qm init
root="$tmp/cfg"
enc="$(printf '%s' "$repo" | sed 's/[^A-Za-z0-9]/-/g')"
harness="$root/projects/$enc/memory"
mkdir -p "$root/projects/$enc"
cfg="$tmp/config-repo"; mkdir -p "$cfg/memories/global"
printf -- '- [g1](g1.md) — g\n' > "$cfg/memories/global/MEMORY.md"
printf -- 'directive — [[g2]]\n' > "$cfg/CLAUDE.md"
printf -- 'x\n' > "$cfg/memories/global/g1.md"
printf -- 'x\n' > "$cfg/memories/global/g2.md"

run() { out="$(printf '{"cwd":"%s"}' "$1" | MEMORY_AUDIT_CONFIG_ROOTS="$root" MEMORY_AUDIT_REPO="$cfg" node "$HOOK")"; ec=$?; }

# CLEAN: correct link, every index line resolves, every global body named -> silence, exit 0
ln -s "$repo/.claude/memory" "$harness"
run "$repo"
check '[ "$ec" = 0 ] && [ -z "$out" ]' "a clean store must print nothing"

# the session runs in a LINKED WORKTREE: the main repository is still the one audited
git -C "$repo" worktree add -q "$tmp/wt" -b wt 2>/dev/null
printf -- '- [Gone](gone.md) — g\n' >> "$repo/.claude/memory/MEMORY.md"
run "$tmp/wt"
check 'printf "%s" "$out" | grep -q "names 1 file(s) that do not exist: gone.md"' "a dangling index line must be reported, from a linked worktree too"
sed -i.bak '/gone.md/d' "$repo/.claude/memory/MEMORY.md"; rm -f "$repo/.claude/memory/MEMORY.md.bak"

# a scope: global memory inside the LINKED store is reported, and left where it is
printf -- '---\nname: gg\nscope: global\n---\nbody\n' > "$repo/.claude/memory/gg.md"
printf -- '---\nname: bodyonly\n---\nscope: global\n' > "$repo/.claude/memory/bodyonly.md"
run "$repo"
check 'printf "%s" "$out" | grep -q "1 memory file(s) in the linked store .* carry scope: global.*: gg.md\."' "a global-tagged file in a linked store must be reported by name"
check '! printf "%s" "$out" | grep -q bodyonly' "a body merely mentioning scope: global must not be reported"
check '[ -f "$repo/.claude/memory/gg.md" ]' "the audit must never move a file"
rm -f "$repo/.claude/memory/gg.md" "$repo/.claude/memory/bodyonly.md"

# DRIFT: the harness path is a real directory
rm "$harness"; mkdir "$harness"; printf -- '- [One](one.md) — one\n' > "$harness/MEMORY.md"
run "$repo"
check 'printf "%s" "$out" | grep -q "is a REAL DIRECTORY holding 1 .md file(s)"' "a real directory where a link belongs must be reported"
check 'printf "%s" "$out" | grep -q "names 1 file(s) that do not exist: one.md"' "the drifted index must be read THROUGH the harness path"

# a link pointing ELSEWHERE
rm -r "$harness"; mkdir -p "$tmp/other"; ln -s "$tmp/other" "$harness"
run "$repo"
check 'printf "%s" "$out" | grep -q "links to .*/other, not to the tracked store"' "a link to the wrong place must be reported"

# MISSING once the project directory exists
rm "$harness"
run "$repo"
check 'printf "%s" "$out" | grep -q "is MISSING"' "a missing link must be reported once the project exists"
# ...but a config root with no directory for the project is silent (it has never run there)
rm -r "$root/projects/$enc"
run "$repo"
check '[ -z "$out" ]' "a config root with no project directory must stay silent"
mkdir -p "$root/projects/$enc"; ln -s "$repo/.claude/memory" "$harness"

# an UNREACHED global body: named by neither index nor CLAUDE.md
printf -- 'x\n' > "$cfg/memories/global/orphan.md"
run "$repo"
check 'printf "%s" "$out" | grep -q "1 global memory body is named by neither .* orphan.md"' "an unreached global body must be reported by name"
check '! printf "%s" "$out" | grep -q "g1.md\|g2.md"' "bodies named by the index or by CLAUDE.md must not be reported"
rm "$cfg/memories/global/orphan.md"

# a repository that does NOT track .claude/memory: no link check (it has not opted in)
plain="$tmp/plain"; mkdir -p "$plain"; git -C "$plain" init -q
penc="$(printf '%s' "$plain" | sed 's/[^A-Za-z0-9]/-/g')"; mkdir -p "$root/projects/$penc/memory"
run "$plain"
check '[ -z "$out" ]' "a repository with no tracked store must not be told to link one"

# outside any repository: still exits 0 and runs the global check only
run "$tmp"
check '[ "$ec" = 0 ] && [ -z "$out" ]' "outside a repository the hook must exit 0 silently when the global store is clean"

[ "$fail" = 0 ] && echo "PASS: memory-store-audit" || exit 1
