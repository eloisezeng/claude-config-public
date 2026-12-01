#!/usr/bin/env bash
#
# Back up "global" (cross-project) Claude memories into this repo.
#
# A memory is backed up iff its frontmatter carries `scope: global`. Such files
# are MOVED into memories/<root>/<projectdir>/<file> and replaced in place with a
# symlink, so the repo becomes the single source of truth and ordinary edits to
# the memory write straight through to the tracked file.
#
# Per-project state memories (no `scope: global`) stay local by default. A project
# OPTS IN to being backed up by having a tree at memories/<root>/<projectdir>/:
# its memories are then moved there and symlinked back, so both machines share
# them and install.sh restores them on a fresh checkout. Projects with no such
# tree are untouched, exactly as before.
#
# Safe to run anytime: idempotent, fast, no-ops when nothing is newly global.
#
# FAILURE VISIBILITY (2026-08-19): the Stop hook runs this under
# `>/dev/null 2>&1 || true`, so without the trap below any failure would be
# perfectly silent — the same failure class that let the config sync rot for
# three days. On non-Mac boxes a nonzero exit emails you@example.edu,
# rate-limited to one mail per 12h.

_sm_fail_alert() {
  local rc=$?
  [ "$rc" -eq 0 ] && return 0
  if [ "$(uname)" != "Darwin" ] && command -v mail >/dev/null 2>&1; then
    local stamp="${TMPDIR:-/tmp}/claude-config-syncmem-mail.stamp"
    local last=0 now; now="$(date +%s)"
    [ -e "$stamp" ] && last="$(stat -c %Y "$stamp" 2>/dev/null || echo 0)"
    if [ $(( now - last )) -gt 43200 ]; then
      printf 'sync-memories.sh FAILED (rc=%s) on %s — global memories are not being routed into claude-config until this is fixed.\n' \
        "$rc" "$(hostname)" \
        | mail -s "claude-config sync-memories FAILED on $(hostname)" \
            you@example.edu >/dev/null 2>&1 && touch "$stamp"
    fi
  fi
  return "$rc"
}
trap _sm_fail_alert EXIT
# Pushing is handled separately by the launchd watcher (memories/ is in its
# WatchPaths) — this script only does the move+symlink.
#
# Restore on a fresh machine is handled by install.sh (re-creates the symlinks).

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

# Repo is wherever this script lives, the same derivation sync.sh / install.sh /
# inject-global-memory.* all use. It used to be hardcoded to "$HOME/dotfiles/claude", which is the
# macOS location ONLY: settings.linux.json runs this from "$HOME/claude-config" (a location
# tests/settings-portable-paths.test.sh pins), so on Linux every promoted memory was mv'd into a
# directory that does not exist there -- invisibly, because the hook runs under `>/dev/null 2>&1 || true`.
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MEM_ROOT="$REPO/memories"
# Same reason for the log: ~/Library/Logs does not exist on Linux, so every log() was silently
# discarded there -- including warn_unindexed, the one thing that reports a memory nothing can load.
case "$(uname)" in
  Darwin) LOG_DIR="$HOME/Library/Logs" ;;
  *)      LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}" ;;
esac
mkdir -p "$LOG_DIR" 2>/dev/null
LOG="$LOG_DIR/claude-config-autopush.log"

log() { { echo "[$(date '+%Y-%m-%d %H:%M:%S')] sync-memories: $*" >>"$LOG"; } 2>/dev/null; }

is_global() {
  # True only if the YAML FRONTMATTER (between the first two --- delimiters)
  # declares scope: global. Scoping to frontmatter avoids misclassifying a memory
  # whose body merely mentions a `scope: global` line (e.g. in a code block).
  # Decide ONLY in END: in awk a mid-stream `exit` still runs END, so any END
  # `exit` would override it. global iff there is an opening ---, a closing ---,
  # and a `scope: global` line strictly between them.
  awk '
    NR==1 { if ($0 !~ /^---[[:space:]]*$/) nofm=1; next }
    !closed && /^---[[:space:]]*$/ { closed=1; next }
    !closed && /^[[:space:]]*scope:[[:space:]]*global[[:space:]]*$/ { found=1 }
    END { exit (!nofm && closed && found ? 0 : 1) }
  ' "$1"
}

warn_unindexed() {
  # The injection hook reads ONLY the index, so a global body with no pointer
  # line would never load. Warn (stderr + log) rather than silently rewrite it.
  local file="$1" index="$2"
  if ! { [ -f "$index" ] && grep -qF "($file)" "$index"; }; then
    echo "sync-memories: UNINDEXED global/$file — add a pointer to memories/global/MEMORY.md" >&2
    log "UNINDEXED global/$file (no pointer in MEMORY.md)"
  fi
}

front_matter_field() {
  # Print one top-level front-matter field's value, unquoted; empty when absent.
  awk -v k="$2" '
    NR==1 { if ($0 !~ /^---[[:space:]]*$/) exit; next }
    /^---[[:space:]]*$/ { exit }
    $0 ~ "^" k ":" { sub("^" k ":[[:space:]]*", ""); gsub(/^"|"$/, ""); print; exit }
  ' "$1"
}

promote_global() {
  # Move one global-scoped memory into the flat store AND move its index line
  # with it, as ONE step. Before 2026-11-20 promotion moved only the body: the
  # project index kept a line naming a file that was gone, the global index got
  # no line, and the only signal was an UNINDEXED entry in a log nobody reads
  # (measured: three bodies loaded by no session, one for nine days).
  #
  # Order is deliberate: append the global line first, then move the body, then
  # drop the project line, so a run killed part-way leaves a duplicate pointer,
  # never a body that no index names. The project index is rewritten THROUGH any
  # symlink (cat >, never mv over it), because an opted-in project's MEMORY.md is
  # a link into a tracked tree and replacing the link would detach it.
  #   $1 source memory file   $2 destination in the global store
  #   $3 project MEMORY.md    $4 global MEMORY.md   $5 move|drop (drop: identical body already stored)
  local src="$1" dest="$2" pindex="$3" gindex="$4" how="$5" file line="" desc tmpf
  file="$(basename "$src")"
  [ -f "$pindex" ] && line="$(grep -F "($file)" "$pindex" | head -n 1)"
  if [ -z "$line" ]; then
    desc="$(front_matter_field "$src" description)"
    [ -n "$desc" ] || desc="$(front_matter_field "$src" name)"
    line="- [${file%.md}]($file) — $desc"
  fi
  if ! { [ -f "$gindex" ] && grep -qF "($file)" "$gindex"; }; then
    mkdir -p "$(dirname "$gindex")"
    printf '%s\n' "$line" >>"$gindex"
    log "indexed global/$file"
  fi
  if [ "$how" = move ]; then
    mkdir -p "$(dirname "$dest")"
    mv "$src" "$dest"
    log "promoted global/$file"
  else
    rm -f "$src"
    log "deduped (already global) global/$file"
  fi
  if [ -f "$pindex" ] && grep -qF "($file)" "$pindex"; then
    # `>"$pindex"` truncates BEFORE cat runs, so rewrite only once the filtered copy
    # provably exists: grep exits 0 (lines kept) or 1 (none kept); 2 is an error.
    local grc=0
    if tmpf="$(mktemp "${TMPDIR:-/tmp}/sync-memories-index.XXXXXX")" && [ -f "$tmpf" ]; then
      grep -vF "($file)" "$pindex" >"$tmpf" || grc=$?
      if [ "$grc" -le 1 ]; then
        cat "$tmpf" >"$pindex"
        log "moved index line for global/$file out of $pindex"
      else
        log "FAILED to drop index line for global/$file from $pindex (grep rc=$grc); left unchanged"
      fi
      rm -f "$tmpf"
    else
      log "FAILED to drop index line for global/$file from $pindex (mktemp); left unchanged"
    fi
  fi
  warn_unindexed "$file" "$gindex"
}

for root in claude claude1; do
  base="$HOME/.$root/projects"
  [ -d "$base" ] || continue

  # Iterate real (non-symlink) memory files, excluding the per-project index.
  while IFS= read -r f; do
    [ -L "$f" ] && continue          # already backed up (symlink into repo)
    if ! is_global "$f"; then
      # Project-local memory. Backed up ONLY for projects that opt in by having a
      # tree at memories/<root>/<projectdir>/ -- otherwise left untouched and local,
      # exactly as before. The layout is the one install.sh's restore_memories
      # re-creates, so a second machine picks these up as symlinks automatically.
      pdir="${f#"$base"/}"; pdir="${pdir%%/*}"
      tree="$MEM_ROOT/$root/$pdir"
      [ -d "$tree" ] || continue
      lfile="$(basename "$f")"
      ldest="$tree/$lfile"
      if [ -e "$ldest" ]; then
        cmp -s "$f" "$ldest" || { log "CONFLICT (skipped, repo differs): $root/$pdir/$lfile"; continue; }
        rm -f "$f"; ln -sfn "$ldest" "$f"
        log "relinked local $root/$pdir/$lfile"
        continue
      fi
      mv "$f" "$ldest"
      ln -sfn "$ldest" "$f"
      log "backed up local $root/$pdir/$lfile"
      continue
    fi
    # A project MEMORY.md is an index, never a global body: promoting it would
    # clobber memories/global/MEMORY.md. Excluded here rather than in the find so
    # the local-backup branch above can still cover it.
    [ "$(basename "$f")" = "MEMORY.md" ] && continue

    # .../projects/<projectdir>/memory/<file>  ->  flat global store
    file="$(basename "$f")"
    dest="$MEM_ROOT/global/$file"        # FLAT global namespace
    index="$MEM_ROOT/global/MEMORY.md"

    pindex="$(dirname "$f")/MEMORY.md"   # the project index that names this body

    if [ -e "$dest" ]; then
      if cmp -s "$f" "$dest"; then
        # identical already in store: drop local, no symlink, index line moves too
        promote_global "$f" "$dest" "$pindex" "$index" drop
      else
        log "CONFLICT (skipped, repo differs): global/$file"
      fi
      continue
    fi

    promote_global "$f" "$dest" "$pindex" "$index" move   # NO symlink-back
  done < <(find "$base" -type f -path '*/memory/*.md' 2>/dev/null)
done
