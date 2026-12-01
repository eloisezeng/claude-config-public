# Model routing — which Codex tier runs which stage

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

(The rule "ALWAYS set the effort explicitly" stays in SKILL.md, because it binds every call.)

## Model routing — which Codex tier runs which stage

Codex exposes three GPT-5.6 tiers plus an effort ladder.
The tier sets capability; the effort sets how hard it thinks.
Read the live ladder with:

```
python3 -c "import json,os;d=json.load(open(os.path.expanduser('~/.codex/models_cache.json')));[print(m['slug'],m.get('default_reasoning_level'),[x['effort'] for x in m.get('supported_reasoning_levels') or []]) for m in d['models']]"
```

Re-verified on **the user's Mac** 2026-08-17 against `~/.codex/models_cache.json` (CLI 0.146.0):

| Tier | slug | Supported efforts | Default |
| --- | --- | --- | --- |
| Sol | `gpt-5.6-sol` | low…xhigh, `max`, `ultra` | **`low`** |
| Terra | `gpt-5.6-terra` | low…xhigh, `max`, `ultra` | `medium` |
| Luna | `gpt-5.6-luna` | low…xhigh, `max` | `medium` |
| (prev) | `gpt-5.5` | low…xhigh | `medium` |
| (prev) | `gpt-5.4` | low…xhigh | `medium` |
| (prev) | `gpt-5.4-mini` | low…xhigh | `medium` |

> **Tier availability and installed profiles are PER-MACHINE. This table is not portable.**
> This repo is shared with a fork whose machine has a different account and a different
> profile set, so never carry a routing flag from one machine's notes to another.
>
> Measured differences seen so far:
> - **the user's Mac** (ChatGPT auth, CLI 0.153.2), re-measured live **2026-11-19** with a one-word
>   prompt per tier: **only the `gpt-5.6` family answers.** `gpt-5.6-sol`, `gpt-5.6-terra` and
>   `gpt-5.6-luna` all return rc=0. `gpt-6.2-sol`, `gpt-6-sol` and `gpt-6-luna` are all PRESENT in
>   `~/.codex/models_cache.json` and all return `400 invalid_request_error ... model_not_found`:
>   "The 'gpt-6.2-sol' model is not supported when using Codex with a ChatGPT account." So the
>   catalog now lists three generations this account cannot use, which is the strongest form yet of
>   this section's own warning — trust a live probe, not the listing. No `~/.codex/*.config.toml`
>   profiles exist, so every `-p` route is refused by the launcher with rc 2.
> - **the user's Mac** (ChatGPT auth, CLI 0.146.0): all three 5.6 tiers present. `-p sol` runs
>   `gpt-5.6-sol` at `high` — verified live 2026-08-17, not read from the catalog.
> - **deathstrxder's Windows machine** (different ChatGPT account, CLI 0.147.0): `-m gpt-5.6-sol`
>   returns `400 invalid_request_error: The 'gpt-5.6-sol' model is not supported when using
>   Codex with a ChatGPT account`, and the slug is absent from that machine's catalog. Terra is
>   the ceiling there, with `terrax`/`terramax` profiles that do **not** exist on the Mac.
> - **your-university cluster** (CLI 0.146.0): no profile files at all; base config is `gpt-5.6-sol`.
>
> **An unknown `-p <name>` is not an error — it silently falls through to the base config.**
> Measured on the Mac 2026-08-17: `-p terrax` (absent here) ran `gpt-5.6-sol` at reasoning
> effort **`none`**, while the caller believed it had asked for Terra/xhigh. The verdict looks
> identical to a real one.
>
> `run-codex.sh` now **refuses** a `-p` naming a profile with no matching
> `$CODEX_HOME/<name>.config.toml`, and prints the tier the run actually used from codex's own
> banner. Read that banner line, never the flag you passed.

**Context window is 272,000 tokens** (`context_window` in the model catalog), with `effective_context_window_percent: 95` — the same for all three 5.6 tiers and for 5.5.
Secondary write-ups quote a 1.5M window for the GPT-5.6 family; that is not what this CLI exposes, and sizing a prompt to it will overflow.
Read `context_window` from `~/.codex/models_cache.json` rather than trusting a blog.

### Selecting a tier — real syntax

There is **no `--effort` flag on the Codex CLI**; that flag belongs to the `codex:*` plugin's companion script, not to `codex exec`.
Set effort one of these two ways:

```
codex exec -m gpt-5.6-sol -c model_reasoning_effort="xhigh" -s read-only -C <worktree> ...
codex exec -p solx -s read-only -C <worktree> ...
```

`-p <name>` layers `$CODEX_HOME/<name>.config.toml` over the base config, and an explicit `-m` / `-c` on the same command line still wins over the profile.
**On the user's Mac NO profile files exist** (re-measured **2026-10-28**: `ls ~/.codex/*.config.toml` matches nothing, and `run-codex.sh` therefore refuses every `-p` route with rc 2 before spending anything — measured live on `-p terra`).
So pass the tier and the effort explicitly: `-m gpt-5.6-terra -c model_reasoning_effort="high"`, `-m gpt-5.6-sol -c model_reasoning_effort="xhigh"`.
This claim has now flipped three times — no profiles on 2026-09-09, all four on 2026-10-26, none on 2026-10-28 — so the table below is a record of what the names MEAN, never a promise that they resolve.

| Profile | model | effort | present 2026-10-28? |
| --- | --- | --- | --- |
| `luna` | `gpt-5.6-luna` | `low` | **no** |
| `terra` | `gpt-5.6-terra` | `high` | **no** |
| `sol` | `gpt-5.6-sol` | `high` | **no** |
| `solx` | `gpt-5.6-sol` | `xhigh` | **no** |

**The date on that claim is load-bearing, not bookkeeping** (spec §9.5.1 of the reviewer-escape arc): the launcher's tier selection reads it, a stale claim routes a run to a tier nobody chose, and this very note has now been wrong in BOTH directions within seven weeks.
So always run `ls ~/.codex/*.config.toml` rather than trusting any of this, write the date beside any answer you record, and read the tier back off codex's own banner line rather than off the flag you passed.
The set differs per machine and, as both corrections show, per month on one machine.

A profile name with no matching file is not a codex error — it silently falls back to the base config, so `run-codex.sh` refuses it instead (see the preflight above).
Route through `run-codex.sh`; a bare `codex exec -p <name>` has no such guard.

For a route not covered by a profile (Sol at `max`, Terra at `medium` or `ultra`), pass `-m` and `-c` explicitly rather than adding profiles.

### Stage routing

Pick the cheapest tier that can do the job, and escalate only where a miss is expensive:

| Stage | Route | Why |
| --- | --- | --- |
| Textual traceability (does every spec line map to a plan task, and every plan task back to a spec line?) | `-p luna` | Mechanical string-and-structure matching against a document. |
| Discovery sweep / brainstorm angles | `-m gpt-5.6-terra -c model_reasoning_effort="medium"` | Breadth, not depth. |
| Spec and plan convergence rounds; plan-to-diff conformance | `-p terra` | Semantic judgment, everyday depth. |
| **Adversarial review of the diff** (the finding-hunt) | `-p sol` | Review is the stage where a miss ships a bug. |
| Security, migration, money/lifecycle seams, schema rebuilds | `-p solx` | the user's repeat-bug classes live here. |
| One gnarly tightly-coupled bug (a race, an ordering bug) | `-m gpt-5.6-sol -c model_reasoning_effort="max"` | Every clue must stay in ONE reasoning chain — do not split it. No profile covers this route. |
| Whole-codebase audit with independent workstreams | `-m gpt-5.6-terra -c model_reasoning_effort="ultra"` | Spawns internal subagents that decompose and reassemble. Highest spend — see the budget rule. |

Do not put semantic judgment on the Luna route.
"Does the diff match the plan" is a semantic question, and no inspection of a final diff can establish that a test failed first for the right reason — that requires the recorded red-phase command and output.
Keep Luna for traceability, and demand red/green evidence as an artifact rather than asking any model to infer it.

Max vs ultra is about the *shape* of the problem, not its size.
A small concurrency bug wants `max` because splitting it loses the thread; a large migration wants `ultra` because its workstreams are genuinely independent.

Escalate the prompt before escalating the model.
Per OpenAI's own Codex prompting guidance: tighten the task contract and the verification rules first, and only then raise reasoning.
If a round comes back vague, the usual fix is a missing `<structured_output_contract>`, not a bigger tier.

**Budget.** Published API pricing is Sol \$5/\$30, Terra \$2.50/\$15, Luna \$1/\$6 per 1M input/output tokens.
Those are **API-key prices and are not what the user pays** — this machine authenticates Codex with a ChatGPT subscription, so usage draws on plan allowances and credits instead.
Use the dollar figures only as a *relative weight* between tiers, never as a spend estimate.
The rule that does bind: no usage-based overage without explicit per-action permission.
`ultra` is the one setting whose cost is unbounded in principle (main agent + subagents + tool calls + integration), so treat Sol/`xhigh` as the default ceiling and ask before reaching for `ultra` on a large repo.
