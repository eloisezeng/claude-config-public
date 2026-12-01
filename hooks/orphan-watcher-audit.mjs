#!/usr/bin/env node
/**
 * Report shell wait loops whose session is gone, and kill the narrow class that spends money.
 *
 * WHY THIS EXISTS. On 2026-11-14 the user asked "why's one shell running?". A `ps` sweep found FOUR
 * wait loops alive. One was mine and legitimate. The other three were orphans whose sessions all
 * read `state: done` in their own records, two of them explicitly "retired by handoff.sh":
 *
 *   pid 39435  17d 7h  `until gh-axi run view <run id> ... = completed`  ~75,000 GitHub API calls
 *   pid 25523  15d 5h  `until [ -f $ARC/<lens>-r1.verdict.json ] ...`    local file stats only
 *   pid 77913  11d 24h `until [ -f "$ARC/<lens>-r2.verdict.json" ]`        local file stats only
 *
 * Every one of them waited on an artifact that its own dead session was the only possible writer
 * of, so none could ever have finished. The same finding had been filed once before, on
 * 2026-11-03, and closed per-instance. The RULE already existed in global memory
 * (`a-standdown-must-disarm-the-shell-watchers`): a stand-down must sweep `ps`, not `state.json`.
 * Nothing enforced it. `handoff.sh`'s retire path kills exactly one pid -- the `claude` process,
 * bound five ways -- with no process-group kill and no descendant sweep, and its own header calls
 * retirement "two writes and a signal". The gap is by construction.
 *
 * THE TWO WORDS THAT MATTER, because they are not the same session:
 *
 *   ARMER   -- the session that started the loop. Its uuid is in the loop's own argv.
 *   SUBJECT -- the thing the loop waits on: a file, a CI run, another seat.
 *
 * A poll loop's only product is a line of output delivered to its armer, so an armer that is gone
 * makes the loop useless no matter what its subject does. A DISPATCHER (`handoff.sh --watch`) is
 * the opposite shape: its subject is a third-party seat, so a dead armer says nothing about it.
 * Measured on the same sweep: one live dispatcher, pid 56393, whose armer had been retired and
 * whose subject session was working. Keying on the armer alone would have killed it mid-flight.
 * Dispatchers are therefore reported and never killed, which is the user's decision of 2026-11-16.
 *
 * THE KILL IS DELIBERATELY NARROW. The user's instruction was "make sure the auditor doesn't
 * accidentally terminate legitimate processes", so every one of these must hold at once:
 *
 *   1. The process is a shell wait loop, matched on shape (a loop keyword AND a sleep).
 *   2. It is not a dispatcher, and not this auditor or any ancestor of it.
 *   3. Its argv carries exactly ONE session uuid. Zero or several, and the armer is not identified.
 *   4. That armer resolves to a job record whose state is `done` or `failed`. Measured over 295
 *      records in both roots: 289 `done`, 5 `blocked`, 1 `failed`. A session AWAITING INPUT reads
 *      `blocked`, so `blocked` is alive; any other value, an unreadable record, and a session with
 *      no record at all are all treated as alive. A kill needs a positive terminal record written
 *      by the dispatcher, never an inference from idleness -- which is also why an interactive
 *      session's loop can only ever be reported.
 *   4b. No live process on the machine carries the armer's uuid, other than wait loops themselves.
 *      This probe exists because the record in (4) CAN BE STALE, measured on this machine
 *      2026-11-16: SEVEN sessions read `done` or `failed` while a live `claude --resume` process
 *      was running for them, one of them for over two days. Resuming a retired seat does not
 *      rewrite its record, so the record alone would call a live session dead. A resumed process
 *      carries its own transcript path -- and therefore its uuid -- in its argv, so presence is
 *      directly measurable, and positive presence OVERRIDES a terminal record. Wait loops are
 *      excluded from vouching: two orphans armed by one dead session both carry its uuid, and
 *      letting them answer for it is a gate reading its verdict from the gated party.
 *   5. The armer is not the session running this audit.
 *   6. Its command holds no token suggesting the body acts outwardly once the wait ends. A loop
 *      ending in a merge or a push has an effect that outlives its armer, and cancelling that is
 *      not this hook's call.
 *   7. Its predicate calls a network service. The local-file pollers cost nothing measurable, so
 *      they are reported; the API poller cost ~75,000 calls.
 *   8. It is at least MIN_KILL_AGE_HOURS old (6 by default). This is the real safety margin, and
 *      it is a measurement rather than a guess: every CI run and deploy in this estate finishes
 *      inside an hour, and the three real orphans were 11 to 17 DAYS old, which is 44x the floor.
 *      `bin/wait-until` caps its own waits at 4 hours for exactly this reason, so a loop armed
 *      through the helper can never reach this floor and the kill set is precisely the loops that
 *      bypassed it.
 *
 * FAIL CLOSED, in the one direction that matters. Anything the audit cannot measure -- an
 * unreadable process table, an unparseable elapsed time, a session it cannot resolve -- reports
 * rather than kills. `unknown` is never `dead`. The audit also never fails a session start: every
 * path is wrapped and the exit status is always 0, because a hook that wedges every new session is
 * worse than the waste it prevents.
 *
 * THE DISARM VALVE. Touch `~/.claude/ops/orphan-watcher-audit.off` and the audit reports without
 * killing anything, with no settings edit and no restart.
 *
 * Every kill appends one line to `~/.claude/ops/orphan-watcher-audit.log` naming the pid, the age,
 * the armer, the reason and the full command, because the process is gone afterwards and the
 * ledger is then the only artifact the next diagnosis has.
 */
import { readFileSync, existsSync, readdirSync, appendFileSync, mkdirSync, realpathSync } from 'node:fs'
import { execFileSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'
import { homedir } from 'node:os'
import { join, dirname } from 'node:path'

/** The only two states a dispatcher writes for a seat that is finished. Everything else is alive. */
export const TERMINAL_STATES = new Set(['done', 'failed'])

/** A predicate touching one of these spends money or quota on every poll. */
export const SPEND_TOKENS = [
  'gh ', 'gh-axi', 'curl ', 'wget ', 'flyctl ', 'fly ', 'aws ', 'gcloud ',
  'git fetch', 'git ls-remote', 'npm view', 'ping ',
]

/** A command holding one of these may ACT when its wait ends, so it is never killed. */
export const VETO_TOKENS = [
  ' push', ' merge', 'deploy', 'handoff.sh', 'SendMessage', 'rm ', '--write',
  'publish', 'release', 'batch job', 'fly ssh',
]

const UUID_RE = /[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/g

/** Distinct session uuids a command string carries, in first-seen order. */
export function armerIdsIn(command) {
  return [...new Set(command.match(UUID_RE) || [])]
}

/**
 * What kind of process this is, from its command string alone.
 * A dispatcher is recognised FIRST, because `handoff.sh --watch` is itself a sleep loop and would
 * otherwise match the poll-loop shape and fall into the kill-eligible branch.
 */
export function shapeOf(command) {
  if (/handoff\.sh\b[^\n]*--watch\b/.test(command)) return 'dispatcher'
  if (/\b(until|while)\b/.test(command) && /\bsleep\b/.test(command)) return 'poll-loop'
  return 'not-a-watcher'
}

/** `ps` elapsed time to seconds. Accepts MM:SS, HH:MM:SS and DD-HH:MM:SS; null when unparseable. */
export function etimeSeconds(etime) {
  const m = /^(?:(\d+)-)?(?:(\d+):)?(\d+):(\d+)$/.exec(String(etime).trim())
  if (!m) return null
  return Number(m[1] || 0) * 86400 + Number(m[2] || 0) * 3600 + Number(m[3]) * 60 + Number(m[4])
}

function describeAge(seconds) {
  if (seconds == null) return 'an unknown age'
  const d = Math.floor(seconds / 86400)
  const h = Math.floor((seconds % 86400) / 3600)
  const m = Math.floor((seconds % 3600) / 60)
  if (d > 0) return `${d}d ${h}h`
  if (h > 0) return `${h}h ${m}m`
  return `${m}m`
}

/**
 * THE DECISION, as a pure function over already-measured inputs, so the whole table can be
 * exercised without a process table, a session or a job record.
 *
 * `proc`   { pid, ageSeconds, command, isSelfOrAncestor }
 * `armer`  { ids: string[], state: string }   -- state 'unknown' when it could not be resolved
 * Returns  { verdict: 'kill'|'report'|'ignore', reason }
 */
export function classify(proc, armer, opts = {}) {
  const minKillAgeSeconds = opts.minKillAgeSeconds ?? 6 * 3600
  const spendTokens = opts.spendTokens ?? SPEND_TOKENS
  const vetoTokens = opts.vetoTokens ?? VETO_TOKENS
  const selfSessionId = opts.selfSessionId ?? null
  const killingEnabled = opts.killingEnabled ?? true

  const shape = shapeOf(proc.command)
  if (shape === 'not-a-watcher') return { verdict: 'ignore', reason: 'not a wait loop', shape }
  if (proc.isSelfOrAncestor) {
    return { verdict: 'ignore', reason: 'this audit itself, or an ancestor of it', shape }
  }
  if (shape === 'dispatcher') {
    return { verdict: 'report', reason: 'a dispatcher is reported, never killed', shape }
  }

  const ids = armer.ids ?? []
  if (ids.length === 0) return { verdict: 'report', reason: 'no session id in its argv', shape }
  if (ids.length > 1) {
    return { verdict: 'report', reason: `${ids.length} session ids in its argv, so no single armer`, shape }
  }
  if (selfSessionId != null && ids[0] === selfSessionId) {
    return { verdict: 'report', reason: 'armed by the session running this audit', shape }
  }
  if (!TERMINAL_STATES.has(armer.state)) {
    return { verdict: 'report', reason: `its armer reads "${armer.state}", which is not finished`, shape }
  }
  const veto = vetoTokens.find((t) => proc.command.includes(t))
  if (veto) {
    return { verdict: 'report', reason: `its body may act when the wait ends ("${veto.trim()}")`, shape }
  }
  const spend = spendTokens.find((t) => proc.command.includes(t))
  if (!spend) {
    return { verdict: 'report', reason: 'it polls locally, so it costs nothing measurable', shape }
  }
  if (proc.ageSeconds == null) {
    return { verdict: 'report', reason: 'its elapsed time could not be read', shape }
  }
  if (proc.ageSeconds < minKillAgeSeconds) {
    return {
      verdict: 'report',
      reason: `it is only ${describeAge(proc.ageSeconds)} old, under the ${Math.round(minKillAgeSeconds / 3600)}h floor`,
      shape,
    }
  }
  if (!killingEnabled) {
    return { verdict: 'report', reason: 'killing is disarmed, so this would otherwise be killed', shape }
  }
  return {
    verdict: 'kill',
    reason: `${describeAge(proc.ageSeconds)} old, polls "${spend.trim()}" every cycle, and its armer reads "${armer.state}"`,
    shape,
  }
}

/* ------------------------------------------------------------------ measurement side ---------- */

/** Every process, as { pid, ppid, ageSeconds, command }. Throws if `ps` cannot be read. */
export function readProcesses(psOutput) {
  const rows = []
  for (const line of psOutput.split('\n')) {
    const m = /^\s*(\d+)\s+(\d+)\s+(\S+)\s+(.*)$/.exec(line)
    if (!m) continue
    rows.push({ pid: Number(m[1]), ppid: Number(m[2]), ageSeconds: etimeSeconds(m[3]), command: m[4] })
  }
  return rows
}

/** The pids from `pid` up to init, so the audit can never judge itself or its own shell. */
export function ancestorsOf(pid, rows) {
  const byPid = new Map(rows.map((r) => [r.pid, r]))
  const chain = new Set()
  let cur = pid
  while (cur && cur > 1 && !chain.has(cur)) {
    chain.add(cur)
    cur = byPid.get(cur)?.ppid
  }
  return chain
}

/**
 * Whether any live process vouches for this session, independently of its job record.
 *
 * Only a NON-WATCHER process counts. A wait loop carries its armer's uuid by construction, so
 * letting one vouch would let a dead session's own orphans prove it alive.
 */
export function armerHasLiveProcess(id, rows, excludePids = new Set()) {
  return rows.some((r) => !excludePids.has(r.pid)
    && shapeOf(r.command) === 'not-a-watcher'
    && r.command.includes(id))
}

/** Configuration roots that hold a job store. This machine has two, and both must be read. */
export function jobRoots(home = homedir()) {
  return readdirSync(home)
    .filter((n) => /^\.claude\d*$/.test(n))
    .map((n) => join(home, n, 'jobs'))
    .filter((p) => existsSync(p))
}

/**
 * session uuid -> state, built once from every job record in every root. A record is matched on
 * `sessionId`, on `resumeSessionId` (a resumed seat keeps its old uuid in the loops it armed), and
 * on the transcript path, which embeds the uuid for records predating those fields.
 */
export function buildArmerIndex(roots) {
  const index = new Map()
  for (const jobs of roots) {
    let dirs = []
    try { dirs = readdirSync(jobs) } catch { continue }
    for (const d of dirs) {
      let rec
      try { rec = JSON.parse(readFileSync(join(jobs, d, 'state.json'), 'utf8')) } catch { continue }
      const state = typeof rec.state === 'string' ? rec.state : 'unknown'
      for (const id of [rec.sessionId, rec.resumeSessionId]) {
        if (typeof id === 'string' && id !== '' && !index.has(id)) index.set(id, state)
      }
      const fromPath = typeof rec.linkScanPath === 'string' ? armerIdsIn(rec.linkScanPath) : []
      for (const id of fromPath) if (!index.has(id)) index.set(id, state)
    }
  }
  return index
}

function killPid(pid) {
  try { process.kill(pid, 'SIGTERM') } catch { return 'already gone' }
  const deadline = Date.now() + 2000
  while (Date.now() < deadline) {
    try { process.kill(pid, 0) } catch { return 'terminated' }
    try { execFileSync('/bin/sleep', ['0.2']) } catch { break }
  }
  try { process.kill(pid, 'SIGKILL') } catch { return 'terminated' }
  try { process.kill(pid, 0) } catch { return 'killed' }
  return 'SURVIVED'
}

/**
 * Audit the live process table. Returns { killed, reported, lines }. Pure decisions come from
 * `classify`; this function only measures, acts and formats.
 */
export function audit({ home = homedir(), selfPid = process.pid, selfSessionId = null, kill = false } = {}) {
  const psOutput = execFileSync('/bin/ps', ['-eo', 'pid=,ppid=,etime=,command='], {
    encoding: 'utf8', maxBuffer: 32 * 1024 * 1024,
  })
  const rows = readProcesses(psOutput)
  if (rows.length === 0) throw new Error('the process table read as empty, so nothing is measured')

  const mine = ancestorsOf(selfPid, rows)
  const candidates = rows
    .filter((r) => shapeOf(r.command) !== 'not-a-watcher')
    .map((r) => ({ ...r, isSelfOrAncestor: mine.has(r.pid) }))

  const index = candidates.length > 0 ? buildArmerIndex(jobRoots(home)) : new Map()
  const disarmed = existsSync(join(home, '.claude', 'ops', 'orphan-watcher-audit.off'))
  const minKillAgeSeconds = Number(process.env.ORPHAN_AUDIT_MIN_KILL_AGE_HOURS || 6) * 3600

  const killed = []
  const reported = []
  for (const proc of candidates) {
    const ids = armerIdsIn(proc.command)
    let state = ids.length === 1 ? (index.get(ids[0]) ?? 'unknown') : 'unknown'
    // A live process outranks the record, which a resume does not rewrite.
    if (ids.length === 1 && TERMINAL_STATES.has(state) && armerHasLiveProcess(ids[0], rows, mine)) {
      state = 'live-process'
    }
    const armer = { ids, state }
    const d = classify(proc, armer, {
      minKillAgeSeconds, selfSessionId, killingEnabled: kill && !disarmed,
    })
    if (d.verdict === 'ignore') continue
    const entry = { ...proc, armer, ...d, age: describeAge(proc.ageSeconds) }
    if (d.verdict === 'kill') {
      entry.outcome = killPid(proc.pid)
      killed.push(entry)
      try {
        const log = join(home, '.claude', 'ops', 'orphan-watcher-audit.log')
        mkdirSync(dirname(log), { recursive: true })
        appendFileSync(log, `${new Date().toISOString()}\t${entry.outcome}\tpid=${proc.pid}\tage=${entry.age}\tarmer=${ids[0]}=${armer.state}\t${d.reason}\t${proc.command}\n`)
      } catch { /* the kill already happened; a ledger write failure must not mask it */ }
    } else {
      reported.push(entry)
    }
  }
  return { killed, reported }
}

function render({ killed, reported }) {
  if (killed.length === 0 && reported.length === 0) return ''
  const out = ['# Orphaned wait loops']
  for (const e of killed) {
    out.push(`- **KILLED pid ${e.pid}** (${e.outcome}) — ${e.reason}`)
    out.push(`  \`${e.command.slice(0, 180)}\``)
  }
  if (reported.length > 0) {
    out.push(`- ${reported.length} wait loop(s) left alone:`)
    for (const e of reported.slice(0, 8)) {
      out.push(`  - pid ${e.pid}, ${e.age}, ${e.shape} — ${e.reason}`)
    }
    if (reported.length > 8) out.push(`  - ...and ${reported.length - 8} more`)
  }
  if (killed.length > 0) out.push('- The kill ledger is `~/.claude/ops/orphan-watcher-audit.log`.')
  return out.join('\n')
}

function main() {
  const argv = process.argv.slice(2)
  const kill = argv.includes('--kill')
  let selfSessionId = null
  if (!process.stdin.isTTY) {
    try { selfSessionId = JSON.parse(readFileSync(0, 'utf8')).session_id ?? null } catch { /* not a hook call */ }
  }
  let text = ''
  try {
    text = render(audit({ selfPid: process.pid, selfSessionId, kill }))
  } catch (err) {
    // Reporting its own blindness is the only honest output here, and it must not fail the session.
    text = `# Orphaned wait loops\n- The audit could not run: ${err?.message ?? err}. Nothing was killed.`
  }
  if (text !== '') process.stdout.write(`${text}\n`)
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
