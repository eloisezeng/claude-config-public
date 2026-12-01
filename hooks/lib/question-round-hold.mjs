// Is this turn a question round posted while the session's own work is still running?
//
// WHY THIS EXISTS. The user, 2026-11-14: grilling rounds arrive while "one shell is running", and
// that shell's result usually changes what the questions ask -- so she answers twice. The
// grill-with-docs skill already said to hold the round until fact-finding reports, and it did not
// help: measured over 2026-10-15..11-14, 6 of 138 question rounds went out with a result-producing
// shell or subagent still running (a CI wait, a vendor-page retry, a research agent, an overnight
// score wait). A session judges for itself whether a task is "fact-finding for this grilling", so
// the rule read its verdict from the party it was meant to gate. This check is the outside reading.
//
// WHAT COUNTS AS RUNNING WORK. isOwnWork() from session-is-done.mjs, the same predicate the chime
// uses: every running background task except an artifact's live-update monitor, which never
// finishes, so holding a round on one would hold it forever. A long-lived SHELL service (a dev
// server) cannot be told from a result-producing shell by the payload alone, so the guard names the
// tasks and lets the session say in one sentence that a service cannot change the questions.

import { isOwnWork } from './session-is-done.mjs'

const ROUND = /^(?:[-*>]\s+)?[*_`]*\s*❓/m

/**
 * Pure decision. Returns the running tasks that hold the round (empty array = no hold), or null
 * when the inputs cannot be read (callers fail OPEN: no hold).
 */
export function tasksHoldingRound(text, backgroundTasks) {
  if (typeof text !== 'string') return null
  if (!ROUND.test(text)) return []
  const tasks = Array.isArray(backgroundTasks) ? backgroundTasks : []
  // One definition of "own work still running", shared with the chime (session-is-done.mjs).
  return tasks.filter(isOwnWork)
}

export function describeTask(t) {
  const what = String(t.description || t.command || 'unnamed task').slice(0, 100)
  return `${t.type || 'task'}: ${what}`
}
