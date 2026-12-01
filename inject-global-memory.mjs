#!/usr/bin/env node
// SessionStart hook: print the global (cross-project) memory index to stdout
// so it loads in EVERY project. Plain stdout (no JSON), always exit 0.
//
// The Windows twin of inject-global-memory.sh. The two runtimes' output is asserted
// BYTE-IDENTICAL, part by part, by tests/inject-budget-parity.test.sh, so every rule
// here has its explanation in the .sh; read that file before changing this one.
//
//   node inject-global-memory.mjs            part 1 (the original registration)
//   node inject-global-memory.mjs --part=N   part N; prints nothing past the last part
//   node inject-global-memory.mjs --all      every part, concatenated
//
// WHY PARTS: the harness inlines a hook's output only under 10,000 characters and
// replaces anything larger with a 2,048-byte preview (measured 2026-11-19: 35 of 303
// entries reached the session). Bare slugs alone exceed that, so the index is laid
// out once into up to PARTS parts of at most PART_BYTES bytes, one hook per part.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

// Keep all four equal to `budget=`, `parts=`, `part_bytes=` and `min_hook=` in
// inject-global-memory.sh. BUDGET history (chars until 2026-11-19, bytes since):
// 8000 -> 12000 (2026-08-19, the user's word) -> 20000 (2026-09-02) -> 24000
// (2026-11-18). It is a cost knob for hook prose only; it never drops a memory.
const BUDGET = 24000;
const PARTS = 6;
const PART_BYTES = 9000;
const MIN_HOOK = 16;
const RESERVE = 200;
const SEP = ' — ';

let mode = 'part';
let part = 1;
for (const a of process.argv.slice(2)) {
  if (a === '--all') mode = 'all';
  else if (/^--part=[1-9]$/.test(a)) part = Number(a.slice('--part='.length));
  else {
    process.stdout.write(
      `# Global memory: unknown argument ${a} -- nothing injected (fix the SessionStart hook command)\n`);
    process.exit(0);
  }
}

const scriptDir = dirname(fileURLToPath(import.meta.url));
const dir = process.env.CLAUDE_GLOBAL_MEMORY_DIR || join(scriptDir, 'memories', 'global');
const idx = `${dir}/MEMORY.md`;

let raw = '';
try { raw = readFileSync(join(dir, 'MEMORY.md'), 'utf8'); } catch { process.exit(0); }
// Strip HTML comments and blank lines; compact `- [slug](slug.md) — hook` to
// `- slug — hook` (lossless: the header names <dir>/<name>.md). Keep in step with
// the sed/awk pipeline in inject-global-memory.sh.
const rows = raw
  .replace(/<!--[\s\S]*?-->/g, '')
  .replace(/^- \[([A-Za-z0-9._-]+)\]\(\1\.md\)/gm, '- $1')
  .split('\n')
  .filter((l) => l.trim() !== '')
  .map((line) => {
    // Where the hook starts. For a link-form entry it is the first SEP AFTER the
    // link's closing paren: an em dash inside the link TEXT belongs to the memory's
    // NAME, and splitting there puts `](slug.md)` inside the hook, where the cap
    // cuts it off -- so that memory's file name reaches no session at all. Measured
    // 2026-11-20: live entry 325 injected as `- [An inherited prediction names a
    // population`. A cap may cut PROSE, which the index still holds; it may never
    // cut a NAME. Keep in step with the same split in inject-global-memory.sh.
    const link = /^- \[[^\]]*\]\([^)]*\)/.exec(line);
    const i = line.indexOf(SEP, link ? link[0].length : 0);
    return i === -1
      ? { prefix: line, hook: [] }
      : { prefix: line.slice(0, i + SEP.length), hook: Array.from(line.slice(i + SEP.length)) };
  });
if (rows.length === 0) process.exit(0);

const bytes = (s) => Buffer.byteLength(s, 'utf8');
const header = (i, n) =>
  `# Global memory (cross-project), part ${i} of ${n} — bodies at ${dir}/<name>.md, ` +
  `unfold with Read; project-local memory overrides these defaults`;
const capBytes = PART_BYTES - bytes(header(PARTS, PARTS)) - 2 - RESERVE - 1;
const totalN = rows.filter((r) => r.prefix.startsWith('- ')).length;
const maxHook = rows.reduce((n, r) => Math.max(n, r.hook.length), 0);

// The line for a row with every hook capped at `cap` characters (code points).
const cutLine = ({ prefix, hook }, cap) => {
  if (hook.length <= cap) return prefix + hook.join('');
  if (cap >= 1) return prefix + hook.slice(0, cap - 1).join('') + '…';
  return prefix.endsWith(SEP) ? prefix.slice(0, -SEP.length) : prefix;
};

// Next-fit layout at a cap; monotone in the cap, so the binary search is sound.
const layout = (cap) => {
  let total = 0, nParts = 1, used = 0, maxLine = 0;
  for (const r of rows) {
    const b = bytes(cutLine(r, cap)) + 1;
    total += b;
    maxLine = Math.max(maxLine, b);
    if (used > 0 && used + b > capBytes) { nParts += 1; used = 0; }
    used += b;
  }
  return { total, nParts, maxLine };
};
const fits = (cap) => {
  const l = layout(cap);
  return l.nParts <= PARTS && l.maxLine <= capBytes && l.total <= BUDGET;
};

let cap;
if (fits(maxHook)) cap = maxHook;
else {
  let lo = 0, hi = maxHook;
  while (lo < hi) {
    const mid = Math.floor((lo + hi + 1) / 2);
    if (fits(mid)) lo = mid; else hi = mid - 1;
  }
  cap = lo;
}
if (cap < maxHook && cap < MIN_HOOK) cap = 0;

const placed = [];
let abbreviated = 0, lost = 0, dropped = 0, cur = 1, used = 0;
for (const r of rows) {
  const text = cutLine(r, cap);
  const b = bytes(text) + 1;
  if (r.hook.length > cap) { abbreviated += 1; lost += r.hook.length - cap; }
  if (used > 0 && used + b > capBytes) { cur += 1; used = 0; }
  if (cur > PARTS || b > capBytes) {
    if (text.startsWith('- ')) dropped += 1;
    placed.push({ text, owner: 0 });
  } else {
    placed.push({ text, owner: cur });
    used += b;
  }
}
const nParts = Math.min(cur, PARTS);
const pw = nParts === 1 ? 'part' : 'parts';

let notice;
if (dropped > 0) {
  notice = `… (TRUNCATED: ${dropped} of ${totalN} memories are NOT loaded — read ${idx} ` +
    `in full; raise parts= in inject-global-memory.sh and register the new part)`;
  if (bytes(notice) > RESERVE) notice = `… (TRUNCATED: ${dropped} of ${totalN} memories are NOT loaded)`;
} else if (abbreviated > 0) {
  // Both forms carry "N hooks abbreviated to C chars" and "N chars cut"; see the .sh.
  notice = `… (all ${totalN} memories are listed in ${nParts} ${pw}; ${abbreviated} hooks ` +
    `abbreviated to ${cap} chars, ${lost} chars cut — read ${idx} for the full line)`;
  if (bytes(notice) > RESERVE) {
    notice = `… (all ${totalN} memories are listed in ${nParts} ${pw}; ${abbreviated} hooks ` +
      `abbreviated to ${cap} chars, ${lost} chars cut)`;
  }
} else {
  notice = `… (all ${totalN} memories are listed in ${nParts} ${pw})`;
}

const emitPart = (i) => {
  let out = header(i, nParts) + '\n\n';
  for (const p of placed) if (p.owner === i) out += p.text + '\n';
  if (i === nParts) out += notice + '\n';
  return out;
};

let out = '';
if (mode === 'all') for (let i = 1; i <= nParts; i += 1) out += emitPart(i);
else if (part <= nParts) out = emitPart(part);
process.stdout.write(out);
process.exit(0);
