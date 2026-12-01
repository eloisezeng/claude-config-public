#!/usr/bin/env node
/**
 * Refuse an oversized session-start entry AT THE WRITE, not at the next person's test run.
 *
 * WHY THIS EXISTS. `tests/context-budget.test.sh` enforces a per-entry ceiling on CLAUDE.md's
 * working directives and on memories/global/MEMORY.md's index lines. Neither ceiling is named
 * here on purpose: both are read at run time from bin/context-budget.json, whose ratchet only
 * ever moves DOWN, so each sits at its current maximum by construction and a number written
 * into this comment would be wrong from the next ratchet onward. Both files are written by every session on this machine, and the repo
 * auto-commits about once a minute. Measured inside one 25-minute window on 2026-11-16, while an
 * unrelated change was being built: an in-budget directive of 944 B was written at 10:22 and the
 * budget measured green; a sibling's 1,241 B directive arrived at 10:37, and a sibling's 545 B
 * index line at 10:47. The full suite then went red for the session that happened to run it, about
 * two lines it had not written, and repairing the first overflow revealed the second, which the
 * first had been masking.
 *
 * WHY NOT AT COMMIT TIME, which was the first proposal. Every session reads `~/.claude/CLAUDE.md`,
 * which the installer points at the WORKING TREE rather than at a commit, so an oversized entry is
 * live in the next session that starts, committed or not. A commit gate would have stopped it
 * reaching the remote while jamming the once-a-minute auto-committer, and would not have stopped
 * it reaching a single session. The write is the only point at which anything is prevented.
 *
 * THE TWO HALVES, and the honest difference between them.
 *
 *   PreToolUse on Edit|Write -- PREVENTS. It computes what the file WOULD contain and refuses the
 *   write, so the oversized entry never exists.
 *
 *   Stop -- TELLS. A write through `sed`, a python heredoc or any other shell route cannot be
 *   predicted from the command string, so this half measures the artifact instead of intercepting
 *   the writer, once per TURN rather than once per tool call. A turn with ten shell writes pays
 *   one check. The entry has already landed by the time this fires; what it buys is that the
 *   AUTHOR learns in their own turn rather than a stranger learning hours later.
 *
 * ONE RULE, NOT TWO. Both halves shell out to `bin/context-budget.py --check-entries`, which
 * reuses the same `section`/`bullets`/`index_lines` extraction and reads both limits from the same
 * baseline file as the suite. A gate with its own copy of "what an entry is" would drift from the
 * check it exists to satisfy, and the drift would show up as a refused write the suite calls fine.
 *
 * FAIL OPEN, ALWAYS. Exit 2 from the measuring tool means it could not read something, and this
 * hook treats that as allow. Refusing a write because the ratchet tool was unreadable would wedge
 * an author over the tool's own blind spot, and the cost of the mistake it prevents is a trimmed
 * paragraph.
 *
 * NO NAGGING. The Stop half reports a given overflow once per session, keyed on the offending
 * size, so an entry nobody has got round to trimming does not interrupt every turn for ever.
 */
import { readFileSync, writeFileSync, mkdirSync, existsSync, realpathSync, readdirSync } from 'node:fs'
import { execFileSync } from 'node:child_process'
import { homedir, tmpdir } from 'node:os'
import { join, resolve, dirname, basename } from 'node:path'
import { fileURLToPath } from 'node:url'

// Derived from this file's OWN location, not from the home directory, so a test can copy the tool,
// its baseline and the two guarded files into a scratch tree and exercise the REAL resolution
// against a mutated limit. A hardcoded path would have forced the test to trust a second copy of
// the rule, which is the drift this hook exists to prevent one level down.
const REPO = join(dirname(fileURLToPath(import.meta.url)), '..')
const TOOL = join(REPO, 'bin', 'context-budget.py')
const GUARDED = [join(REPO, 'CLAUDE.md'), join(REPO, 'memories', 'global', 'MEMORY.md'), ...(existsSync(join(REPO, 'directives')) ? readdirSync(join(REPO, 'directives')).filter((f) => f.endsWith('.md')).map((f) => join(REPO, 'directives', f)) : [])]
// Per-session, per-machine state, so it lives outside the repo. The env override exists so the
// test suite does not write into the real operational directory; nothing else sets it.
const STATE_DIR = process.env.CONTEXT_ENTRY_GATE_STATE
  || join(homedir(), '.claude', 'ops', '.context-entry-gate')

/**
 * The path with every symlink followed, falling back to the parent's real path plus the basename
 * for a file that does not exist yet (a Write creating one), and to a plain resolve as a last
 * resort.
 *
 * This is NOT fastidiousness. `~/.claude/CLAUDE.md` is a symlink the installer points at
 * `~/dotfiles/claude/CLAUDE.md`, and the symlink is the path a session naturally edits. Comparing
 * unresolved paths made the gate miss exactly that write, and it also made this hook's own test
 * vacuous, because macOS resolves a scratch directory through `/var` -> `/private/var` and the
 * copied hook then guarded nothing at all while its in-budget case passed.
 */
function realish(p) {
  try { return realpathSync(p) } catch { /* the file may not exist yet */ }
  try { return join(realpathSync(dirname(p)), basename(p)) } catch { /* nor may its parent */ }
  return resolve(p)
}

/** Whether this path is one of the two files the session-start ratchet governs. */
export function isGuarded(path, guarded = GUARDED) {
  if (typeof path !== 'string' || path === '') return false
  const real = realish(path)
  return guarded.some((g) => realish(g) === real)
}

/**
 * What the file would contain after this tool call, or null when it cannot be determined.
 * A Write supplies the whole content. An Edit supplies a replacement, which has to be applied to
 * what is on disk -- and if the old text is not found, the edit would fail anyway, so returning
 * null (allow) leaves that refusal to the tool that owns it.
 */
export function proposedContent(toolName, input, read = (p) => readFileSync(p, 'utf8')) {
  if (toolName === 'Write') return typeof input?.content === 'string' ? input.content : null
  if (toolName !== 'Edit') return null
  const { file_path: path, old_string: from, new_string: to, replace_all: all } = input ?? {}
  if (typeof from !== 'string' || typeof to !== 'string') return null
  let current
  try { current = read(path) } catch { return null }
  if (!current.includes(from)) return null
  return all ? current.split(from).join(to) : current.replace(from, to)
}

/** Run the one rule. Returns { over: boolean, detail: string } and treats "could not read" as allow. */
function measure(targetPath, contentPath = null) {
  const args = ['--check-entries', targetPath]
  if (contentPath) args.push('--content-from', contentPath)
  try {
    execFileSync('python3', [TOOL, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })
    return { over: false, detail: '' }
  } catch (err) {
    // 1 = an entry is over its limit. 2 = unreadable, which this hook treats as allow. Anything
    // else is the tool itself failing, which is also allow.
    if (err?.status === 1) return { over: true, detail: String(err.stderr ?? '') }
    return { over: false, detail: '' }
  }
}

function refuse(detail) {
  process.stderr.write(detail.trimEnd() + '\n')
  process.exit(2)
}

function preToolUse(hook) {
  const path = hook?.tool_input?.file_path
  if (!isGuarded(path)) return
  const content = proposedContent(hook.tool_name, hook.tool_input)
  if (content == null) return
  const tmp = join(tmpdir(), `context-entry-gate-${process.pid}.md`)
  try {
    writeFileSync(tmp, content)
    const { over, detail } = measure(path, tmp)
    if (over) {
      refuse(`This write would put an oversized entry into a file every session loads.\n\n${detail}`)
    }
  } catch { /* fail open */ }
}

/** The size already reported to this session, so one overflow interrupts one turn and not every turn. */
function alreadyReported(sessionId, signature) {
  if (!sessionId) return false
  const f = join(STATE_DIR, `${String(sessionId).replace(/[^\w-]/g, '')}.json`)
  let seen = {}
  try { if (existsSync(f)) seen = JSON.parse(readFileSync(f, 'utf8')) } catch { seen = {} }
  if (seen.signature === signature) return true
  try {
    mkdirSync(STATE_DIR, { recursive: true })
    writeFileSync(f, JSON.stringify({ signature, at: new Date().toISOString() }))
  } catch { /* reporting matters more than remembering that it was reported */ }
  return false
}

function stop(hook) {
  if (hook?.stop_hook_active) return
  const found = []
  for (const path of GUARDED) {
    const { over, detail } = measure(path)
    if (over) found.push(detail.trimEnd())
  }
  if (found.length === 0) return
  const body = found.join('\n')
  // Keyed on the content of the complaint: a DIFFERENT overflow is reported again, the same one is not.
  if (alreadyReported(hook?.session_id, body.length + ':' + body.slice(0, 120))) return
  refuse(`A file every session loads currently holds an oversized entry. If this turn wrote it, `
    + `trim it now; it is live for every session that starts, committed or not.\n\n${body}`)
}

function main() {
  if (process.stdin.isTTY) return
  let hook
  try { hook = JSON.parse(readFileSync(0, 'utf8')) } catch { return }
  try {
    if (hook.hook_event_name === 'Stop') stop(hook)
    else preToolUse(hook)
  } catch { /* fail open: never block an author over this hook's own failure */ }
}

// Compared as REAL paths. `import.meta.url` is always fully resolved while `process.argv[1]` is
// the path as invoked, so the usual `file://${process.argv[1]}` form is false whenever a symlink
// is anywhere in the path -- and `~/.claude/hooks/` is a symlink farm. The hook then exits 0
// having done nothing, which is indistinguishable from a clean run. It is how this file's own
// scratch-tree tests silently passed while measuring nothing at all.
const invokedDirectly = (() => {
  try { return realpathSync(process.argv[1]) === fileURLToPath(import.meta.url) } catch { return false }
})()
if (invokedDirectly) main()
