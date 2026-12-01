// Is this session finished, with nothing left for Claude to do?  -> the turn-end chime.
//
// the user, 2026-11-14 (third rule of the day, superseding "ring only when the turn asks her
// something"): "the chime should play if the session is done and there's nothing left for claude to
// do i.e. claude did not handoff this session to another."
//
// NOT DONE (quiet):
//   - the session still has its own work running: a shell or subagent background task, or a monitor
//     other than an artifact's live-update stream (those are opened by every published page and never
//     end, so counting them would silence every session that ever published one);
//   - its last named end-state is RUNNING (the next action is already dispatched -- verified by
//     verify-state-claim.mjs) or HANDED OFF (the work moved to another session);
//   - with no state line at all, a `claude attach <job id>` line, which every handoff ends with;
//   - a scheduled wake-up (`session_crons` non-empty): the session will come back on its own.
// DONE (ring): everything else -- a finished report, a question, a BLOCKED turn.
// A question round posted beside running work is therefore quiet by the first rule, matching
// hold-questions-while-work-runs.mjs, which sends that round back.
//
// CLI: reads the Stop hook's JSON on stdin; exits 0 (done: ring), 1 (not done: quiet), or 2 (no
// readable message: the caller rings, so a real stop is never silent).

// "State: RUNNING", "**State:** RUNNING", and the sentence form "The state is **RUNNING**" (measured:
// the one stateless miss in a replay of 183 turn ends, 2026-11-11..14).
const STATE = /\bstate(?:\s+is)?\s*[*_`]*\s*[:—-]?\s*[*_`]*\s*(RUNNING|HANDED OFF|BLOCKED)\b/gi;
const ATTACH = /\bclaude attach [0-9a-f]{8}\b/;
const ARTIFACT_STREAM = /^live updates for artifact\b/i;

export function isOwnWork(t) {
  if (!t || t.status !== 'running') return false;
  if (t.type === 'monitor') return !ARTIFACT_STREAM.test(String(t.description || ''));
  return true;
}

export function lastState(text) {
  let last = null;
  for (const m of text.matchAll(STATE)) last = m[1].toUpperCase();
  return last;
}

/** true = done (ring), false = Claude still has something to do (quiet), null = unreadable. */
export function sessionIsDone(text, backgroundTasks, sessionCrons) {
  if (typeof text !== 'string' || text.trim() === '') return null;
  const tasks = Array.isArray(backgroundTasks) ? backgroundTasks : [];
  if (tasks.some(isOwnWork)) return false;
  // A scheduled wake-up means the session comes back on its own (0 of 183 turns had one, measured).
  if (Array.isArray(sessionCrons) && sessionCrons.length > 0) return false;
  const state = lastState(text);
  if (state === 'RUNNING' || state === 'HANDED OFF') return false;
  if (state === null && ATTACH.test(text)) return false;
  return true;
}

const isMain = import.meta.url === `file://${process.argv[1]}`;
if (isMain) {
  let raw = '';
  process.stdin.on('data', (d) => (raw += d));
  process.stdin.on('end', () => {
    let verdict = null;
    try {
      const p = JSON.parse(raw);
      verdict = sessionIsDone(p.last_assistant_message, p.background_tasks, p.session_crons);
    } catch {
      verdict = null;
    }
    process.exit(verdict === null ? 2 : verdict ? 0 : 1);
  });
}
