#!/usr/bin/env node
/**
 * A turn that claims RUNNING must have something actually running.
 *
 * WHY THIS EXISTS. On 2026-11-03 I ended a turn with "State: RUNNING" while waiting on a worker
 * cron with no watcher armed. The user's reply was "there's no shell in it." The three named
 * end-states (RUNNING / HANDED OFF / BLOCKED) were already a standing directive, and the directive
 * did not help, because RUNNING was a GATE READING ITS VERDICT FROM THE GATED PARTY: I asserted it
 * in the same sentence where I should have checked it. Prose cannot fix that shape. Only a check
 * authored somewhere other than the claim can.
 *
 * WHAT COUNTS AS EVIDENCE, and why each one.
 *
 *   1. A live background process belonging to THIS session. Every shell the harness spawns carries
 *      `CODEX_COMPANION_SESSION_ID='<session uuid>'` inside its command string, so `ps` scoped to
 *      that uuid is a precise per-session probe. Measured: it found the live poll shell and did NOT
 *      match the main `claude` process, which carries no such argv — so the session cannot vouch
 *      for itself.
 *   2. A tool call in this turn with no result yet — an in-process subagent or a tracked task.
 *      These are NOT processes (`pgrep -P` cannot see an in-process subagent), so a process-only
 *      probe would report "nothing running" for a turn that legitimately has a live agent. That
 *      false negative is the reason this second probe exists.
 *
 * FAIL-OPEN IS DELIBERATE, IN ONE DIRECTION ONLY. If anything about the measurement is uncertain —
 * no transcript, unreadable transcript, `ps` unavailable — this hook ALLOWS the turn. It refuses a
 * turn only when it positively measured a RUNNING claim AND positively measured no live work. A
 * guard that wedges a session on its own blind spot is worse than the mistake it prevents, and the
 * mistake here is a mis-stated status line, not a lost deploy.
 *
 * It also never fires twice: `stop_hook_active` means this hook already spoke, so the second pass
 * allows unconditionally rather than looping.
 */
import { readFileSync, realpathSync } from 'node:fs'
import { execFileSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

/** The three named end-states, as the standing directive spells them. */
const RUNNING = /(^|\n)[^\n]{0,40}\bstate\s*[:—-]\s*\**\s*running\b/i

/**
 * THE DECISION, as a pure function so it can be tested without a session, a transcript or a
 * process table. Every input is already measured; this only decides.
 */
export function verdict({ claimsRunning, liveProcs, pendingCalls, measured }) {
  if (!measured) return { block: false, why: 'the measurement itself was unavailable — fail open' }
  if (!claimsRunning) return { block: false, why: 'the turn makes no RUNNING claim' }
  if (liveProcs > 0) return { block: false, why: `${liveProcs} live background process(es)` }
  if (pendingCalls > 0) return { block: false, why: `${pendingCalls} tool call(s) awaiting a result` }
  return {
    block: true,
    why: 'the turn claims RUNNING, and this session has no live background process and no tool '
      + 'call awaiting a result',
  }
}

/** Live shells spawned by THIS session, found by the session uuid the harness puts in their argv. */
function liveProcsFor(sessionId, selfPid) {
  const out = execFileSync('/bin/ps', ['-eo', 'pid=,command='], { encoding: 'utf8' })
  return out.split('\n').filter((line) => {
    if (!line.includes(sessionId)) return false
    const pid = Number(line.trim().split(/\s+/)[0])
    // Never let the hook, or the `ps` it just ran, vouch for the turn.
    return Number.isFinite(pid) && pid !== selfPid && pid !== process.ppid
  }).length
}

/** Tool calls in the last turn with no matching result: an in-process subagent or tracked task. */
function pendingCallsIn(transcriptPath) {
  const lines = readFileSync(transcriptPath, 'utf8').trim().split('\n')
  const issued = new Set()
  const settled = new Set()
  for (const line of lines.slice(-400)) {
    let rec
    try { rec = JSON.parse(line) } catch { continue }
    const content = rec?.message?.content
    if (!Array.isArray(content)) continue
    for (const part of content) {
      if (part?.type === 'tool_use' && part.id) issued.add(part.id)
      if (part?.type === 'tool_result' && part.tool_use_id) settled.add(part.tool_use_id)
    }
  }
  for (const id of settled) issued.delete(id)
  return issued.size
}

function lastAssistantText(transcriptPath) {
  const lines = readFileSync(transcriptPath, 'utf8').trim().split('\n')
  for (let i = lines.length - 1; i >= 0; i--) {
    let rec
    try { rec = JSON.parse(lines[i]) } catch { continue }
    if (rec?.message?.role !== 'assistant') continue
    const content = rec.message.content
    if (!Array.isArray(content)) continue
    const text = content.filter((p) => p?.type === 'text').map((p) => p.text).join('\n')
    if (text.trim() !== '') return text
  }
  return null
}

function main() {
  if (process.stdin.isTTY) return
  let hook
  try { hook = JSON.parse(readFileSync(0, 'utf8')) } catch { return }
  if (hook.stop_hook_active) return

  let claimsRunning = false
  let liveProcs = 0
  let pendingCalls = 0
  let measured = false
  try {
    const text = lastAssistantText(hook.transcript_path)
    if (text == null) return
    claimsRunning = RUNNING.test(text)
    if (!claimsRunning) return
    pendingCalls = pendingCallsIn(hook.transcript_path)
    liveProcs = liveProcsFor(hook.session_id, process.pid)
    measured = true
  } catch {
    return
  }

  const v = verdict({ claimsRunning, liveProcs, pendingCalls, measured })
  if (!v.block) return
  console.error(
    `[state-claim] This turn ends with "State: RUNNING", but ${v.why}.\n`
    + 'RUNNING means the next action is ALREADY DISPATCHED, not that work remains. Either dispatch '
    + 'it now (a tracked background command, a subagent, a handoff) and say what you dispatched, '
    + 'or correct the state line: BLOCKED if a decision only the user can make is in the way, '
    + 'otherwise say plainly that nothing is running and what the next action is.',
  )
  process.exit(2)
}

// Compared as REAL paths, not as `file://${process.argv[1]}`: `import.meta.url` is always fully
// resolved while argv[1] is the path as invoked, so the usual form is FALSE whenever a symlink is
// anywhere in the path -- and `~/.claude/hooks/` is a symlink farm. The hook would then exit 0
// having done nothing, which is indistinguishable from a clean run.
const invokedDirectly = (() => {
  try {
    return realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)
  } catch { return false }
})()
if (invokedDirectly) main()
