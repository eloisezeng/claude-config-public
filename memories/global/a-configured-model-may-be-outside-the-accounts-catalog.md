---
name: a-configured-model-may-be-outside-the-accounts-catalog
description: "A model named in a tool's config can be absent from the signed-in account's catalog, so every call refuses before reading anything and the refusal accuses the launcher — take the names to probe from the tool's own catalog cache, since remembered names are retired ones, and read every probe's WHOLE output"
metadata:
  type: reference
scope: global
---

A config file naming a model is a REQUEST, not a capability.
When the account cannot reach that model the vendor answers `400 model_not_found` with `subreason: model_not_in_accessible_catalog`, before the tool has read one line of the subject, so the failure looks like the launcher's and the natural next move — rerunning, changing flags, reaching for another tool — is wasted.

Read the error for the MODEL NAME and then settle the catalog by probing one name with a one-token prompt, because a CLI that cannot list its catalog (`codex models list` is not a command in `codex-cli 0.153.2`) leaves probing as the only measurement.
Fix the config rather than each call site: the per-call `-c model=` override is a workaround that every future seat has to know.

**Take the names to probe from the tool's own catalog cache, never from memory.** `~/.codex/models_cache.json` lists the slugs the vendor offered this account, and a list of remembered names is a list of RETIRED names, so a uniform refusal across it says nothing about the account. A cached slug is still only an offer: probe each one, because the cache can list names the account is refused.

**Measured 2026-11-28 on this machine.** `~/.codex/config.toml` named `model = "gpt-5.5"`, which this ChatGPT-signed-in account cannot reach, so every run passing no `-m` refused. Seven remembered names (`gpt-5.5`, `gpt-5.1`, `gpt-5.1-codex`, `gpt-5.1-codex-max`, `gpt-5-codex`, `gpt-5.1-codex-mini`, `codex-mini-latest`) were all refused and read as an account problem. Ten names taken from the cache were then probed once each: `gpt-5.6-luna`, `gpt-5.6-terra`, `gpt-5.6-sol`, and `gpt-6-astra` answered, and six `gpt-6*` names were refused. The codex-converge skill already said to pass `-m gpt-5.6-terra` explicitly on this machine, so the loop had been runnable throughout.
The same file defined NO profiles, so `run-codex.sh -p sol` refused with its own message, which is a second refusal with a different cause and the same appearance.

**Read each probe's whole output.** A `grep | head -1` over a run that prints its model banner BEFORE its error reports the banner, so a refused model reads as accepted and the write-up inverts — `[[a-control-must-match-the-probes-shape]]`.
Verify the tier from the run-log banner and never from the flag you passed — `[[codex-model-tiers-and-effort-routing]]`.
