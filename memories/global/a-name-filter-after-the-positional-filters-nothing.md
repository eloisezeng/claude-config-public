---
name: a-name-filter-after-the-positional-filters-nothing
description: node --test ignores a --test-name-pattern written after the file path, so every test runs and a per-mutant filter reads as selecting the whole file
metadata:
  type: reference
  scope: global
---

`node --test <file> --test-name-pattern <pat>` runs EVERY test in the file: the flag after the positional does not filter.
Written before the positional — `node --test --test-name-pattern <pat> <file>` — it filters.
This is the opposite order from [[an-optional-value-flag-eats-the-next-positional]], whose rule is positionals first, so the order is per-tool and must be measured rather than assumed.

The symptom is not an error.
A mutation harness driving one named killer per mutant reports every mutant `MULTI-SELECT ... selected 21 tests (expected exactly 1)` — the filter selected the whole file — which reads as a naming problem in the mutants rather than as an argument-order problem in the command.
The tell is that the selected count EQUALS the file's whole test count.

So for `~/dotfiles/claude/skills/codex-converge/mutate.py` on a `node --test` suite the template is `--test-cmd='node --test {filter} {test}' --filter-flag=--test-name-pattern`, and the pattern is a REGEX ([[a-test-name-filter-is-a-regex]]): a test title carrying `(S-84)` needs `\(S-84\)` or it matches nothing, which that harness reports as MISARMED rather than as a survivor.

Measured 2026-11-30 in `your-extension-project`: six mutants, all six MULTI-SELECT at 21 of 21 tests with the flag last, all six KILLED by exactly one named test with it first.
