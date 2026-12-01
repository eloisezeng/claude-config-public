#!/usr/bin/env node
/**
 * Audit, at SessionStart, that the memory a session loads is the memory that exists.
 *
 * WHY THIS EXISTS. Measured 2026-11-20 on one project: its harness memory path
 * (`<config-root>/projects/<encoded-repo>/memory`) was a plain directory holding 3 index lines
 * while the repository's tracked store held 28 memories, so every session booted with 3 and could
 * open 1. Separately, sync-memories.sh had moved three `scope: global` bodies into the global store
 * without a pointer, so no index named them. Every write path involved reported success, and the
 * only signal was an UNINDEXED line in a log file nobody reads. This hook prints into the session's
 * own context, which is the one place such a report is read.
 *
 * WHAT IT CHECKS:
 *   For the session's own repository (the MAIN worktree, which is where the harness keys memory),
 *   in every config root:
 *     1. If the repository tracks `.claude/memory/`, the harness path must be a symlink resolving
 *        to it — not a real directory, not a link elsewhere, not missing once the project exists.
 *     2. Every `](x.md)` link in the index read THROUGH the harness path must open a file.
 *     3. A linked store must hold no `scope: global` memory: sync-memories.sh does not descend
 *        symlinked directories, so such a file would never reach the global store. It is reported,
 *        never moved, because moving it would delete a tracked file from the project repository.
 *   For the global store:
 *     4. Every body must be named by the global index `(file.md)` or by CLAUDE.md `[[slug]]`; the
 *        injection hook reads only those two, so any other body reaches no session.
 *
 * FAIL OPEN: always exits 0, prints nothing when every check passes. GENERIC: names no project.
 *
 * Test hooks (environment): MEMORY_AUDIT_CONFIG_ROOTS (colon-separated, default every `~/.claude*`
 * directory), MEMORY_AUDIT_REPO (the config repository holding memories/global and CLAUDE.md,
 * default the directory above this file).
 */
import { execFileSync } from 'node:child_process'
import { existsSync, lstatSync, readdirSync, readFileSync, realpathSync } from 'node:fs'
import { homedir } from 'node:os'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const LIST_LIMIT = 5

const readStdin = () => {
  try { return readFileSync(0, 'utf8') } catch { return '' }
}

const git = (cwd, args) => {
  try {
    return execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', timeout: 5000, stdio: ['ignore', 'pipe', 'ignore'] }).trim()
  } catch { return '' }
}

// The harness names a project directory by replacing every non-alphanumeric character of the
// absolute path with '-': /home/u/src/app.v2 -> -home-u-src-app-v2.
export const encodeProjectPath = (p) => p.replace(/[^A-Za-z0-9]/g, '-')

// global iff an opening ---, a closing ---, and a `scope: global` line strictly between them —
// the same rule sync-memories.sh's is_global applies.
const isGlobalScoped = (text) => {
  const lines = text.split('\n')
  if (!/^---\s*$/.test(lines[0] ?? '')) return false
  let found = false
  for (const line of lines.slice(1)) {
    if (/^---\s*$/.test(line)) return found
    if (/^\s*scope:\s*global\s*$/.test(line)) found = true
  }
  return false
}

const mdFiles = (dir) => {
  try { return readdirSync(dir).filter((f) => f.endsWith('.md')) } catch { return [] }
}

const realOrNull = (p) => { try { return realpathSync(p) } catch { return null } }

function auditProject(cwd, configRoots) {
  const findings = []
  const common = git(cwd, ['rev-parse', '--path-format=absolute', '--git-common-dir'])
  if (!common) return findings
  const repo = common.endsWith('/.git') ? dirname(common) : resolve(common, '..')
  const store = join(repo, '.claude', 'memory')
  const tracksStore = existsSync(store) && git(repo, ['ls-files', '--', '.claude/memory']) !== ''
  const storeReal = realOrNull(store)

  for (const root of configRoots) {
    const projectDir = join(root, 'projects', encodeProjectPath(repo))
    const harness = join(projectDir, 'memory')
    let st = null
    try { st = lstatSync(harness) } catch { st = null }

    if (tracksStore) {
      if (!st && existsSync(projectDir)) {
        findings.push(`${harness} is MISSING; this repository tracks its memory at ${store}. Repair: ln -s ${store} ${harness}`)
      } else if (st && !st.isSymbolicLink()) {
        const n = mdFiles(harness).length
        findings.push(`${harness} is a REAL DIRECTORY holding ${n} .md file(s), so sessions read it instead of the tracked store ${store}. Fold any file it holds that the store lacks into the store, then: rm -r ${harness} && ln -s ${store} ${harness}`)
      } else if (st && realOrNull(harness) !== storeReal) {
        findings.push(`${harness} links to ${realOrNull(harness) ?? '(nothing)'}, not to the tracked store ${store}`)
      }
    }
    if (!st) continue

    const index = join(harness, 'MEMORY.md')
    if (existsSync(index)) {
      const text = readFileSync(index, 'utf8')
      const dangling = [...text.matchAll(/\]\(([^)\s]+\.md)\)/g)]
        .map((m) => m[1])
        .filter((target) => !/^[a-z]+:/i.test(target) && !existsSync(resolve(harness, target)))
      if (dangling.length) {
        findings.push(`${index} names ${dangling.length} file(s) that do not exist: ${dangling.slice(0, LIST_LIMIT).join(', ')}${dangling.length > LIST_LIMIT ? ', …' : ''}`)
      }
    }

    if (st.isSymbolicLink()) {
      const tagged = mdFiles(harness).filter((f) => f !== 'MEMORY.md' && isGlobalScoped(readFileSync(join(harness, f), 'utf8')))
      if (tagged.length) {
        findings.push(`${tagged.length} memory file(s) in the linked store ${harness} carry scope: global, which sync-memories.sh never promotes from a linked store: ${tagged.slice(0, LIST_LIMIT).join(', ')}. Move each into the global store and its index line into the global index, or drop the tag`)
      }
    }
  }
  return findings
}

function auditGlobal(configRepo) {
  const dir = join(configRepo, 'memories', 'global')
  const indexPath = join(dir, 'MEMORY.md')
  if (!existsSync(indexPath)) return []
  const index = readFileSync(indexPath, 'utf8')
  let claudeMd = ''
  try { claudeMd = readFileSync(join(configRepo, 'CLAUDE.md'), 'utf8') } catch { claudeMd = '' }
  // The topic files under directives/ hold the moved directives, so a [[slug]] named there is reached too.
  try { for (const f of mdFiles(join(configRepo, 'directives'))) claudeMd += readFileSync(join(configRepo, 'directives', f), 'utf8') } catch {}
  const unreached = mdFiles(dir)
    .filter((f) => f !== 'MEMORY.md')
    .filter((f) => !index.includes(`(${f})`) && !claudeMd.includes(`[[${f.slice(0, -3)}]]`))
    .sort()
  if (!unreached.length) return []
  return [`${unreached.length} global memory bod${unreached.length === 1 ? 'y is' : 'ies are'} named by neither ${indexPath} nor CLAUDE.md, so no session loads ${unreached.length === 1 ? 'it' : 'them'}: ${unreached.slice(0, LIST_LIMIT).join(', ')}${unreached.length > LIST_LIMIT ? ', …' : ''}`]
}

function main() {
  let input = {}
  try { input = JSON.parse(readStdin() || '{}') } catch { input = {} }
  const cwd = input.cwd || process.cwd()
  const configRoots = process.env.MEMORY_AUDIT_CONFIG_ROOTS
    ? process.env.MEMORY_AUDIT_CONFIG_ROOTS.split(':').filter(Boolean)
    : readdirSync(homedir()).filter((d) => /^\.claude\d*$/.test(d)).map((d) => join(homedir(), d))
  const configRepo = process.env.MEMORY_AUDIT_REPO || resolve(dirname(realpathSync(fileURLToPath(import.meta.url))), '..')

  const findings = [...auditProject(cwd, configRoots), ...auditGlobal(configRepo)]
  if (!findings.length) return
  process.stdout.write(`# Memory store audit — ${findings.length} problem(s) in what this session's memory loads\n${findings.map((f) => `- ${f}`).join('\n')}\n`)
}

try { main() } catch { /* fail open */ }
process.exit(0)
