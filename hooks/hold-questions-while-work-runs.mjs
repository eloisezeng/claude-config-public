#!/usr/bin/env node
/**
 * Stop hook: a question round (lines starting with ❓) may not go out while this session's own
 * shells or subagents are still running. The decision lives in lib/question-round-hold.mjs, which
 * stop-event.sh also reads so the chime stays quiet for a round this hook sends back.
 *
 * It refuses once: `stop_hook_active` means a Stop hook already spoke this turn, so the second pass
 * allows unconditionally rather than looping. Any unreadable input allows (fail open) -- a guard
 * that wedges a session on its own blind spot is worse than one early question round.
 */
import { readFileSync, realpathSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { tasksHoldingRound, describeTask } from './lib/question-round-hold.mjs'

function main() {
  if (process.stdin.isTTY) return
  let hook
  try { hook = JSON.parse(readFileSync(0, 'utf8')) } catch { return }
  if (hook.stop_hook_active) return
  const holding = tasksHoldingRound(hook.last_assistant_message, hook.background_tasks)
  if (!holding || holding.length === 0) return
  console.error(
    '[hold-questions] This turn posts a question round while this session still has work running:\n'
    + holding.map((t) => `  - ${describeTask(t)}`).join('\n') + '\n'
    + 'the user answers each round ONCE, after every task whose result could change it has reported. '
    + 'If any task above could change a question, write a short note telling her not to answer yet, '
    + 'say which task you are waiting on, end with "State: RUNNING", and post the final round when '
    + 'it reports. If every task above is a long-running service whose output cannot change any '
    + 'question (a dev or preview server), say so in one sentence and end with the BLOCKED state '
    + 'line; the round then stands.',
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
