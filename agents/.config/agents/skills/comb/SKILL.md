---
description: Run a fine-tooth comb over code. Recommends scope before running.
disable-model-invocation: true
name: comb
---

## Steps

1. **Clarify scope** — ask what to comb:
   - Entire repo? Specific paths/modules? Only changed files (git diff)?
   - If >~30 files, warn about cost and suggest narrowing.
   - **Complete when**: scope is narrowed to a specific path set, confirmed by the user.

2. **Establish the standard** — what "clean" means:
   - User gave inline instructions? Use those.
   - User referenced a doc/URL? Load it.
   - User said "no standard"? Infer from project conventions (lint configs, neighbour patterns) and name the assumptions so the user can correct.
   - **Complete when**: a concrete standard is stated — inline, loaded from URL, or inferred and confirmed by the user.

3. **Fan out** — split files into batches (~10–15 each). Dispatch one `task` subagent per batch. Each receives:
   - Its file list (full paths)
   - The standard (inline or pointer to loaded doc)
   - Return violations as: `{file, line, severity, category, description}`
   - Run in parallel.
   - **Complete when**: every batch subagent has returned its violations before proceeding.

4. **Report and reason** — present findings and work with the user on what to fix:
   - Summary counts (category + file)
   - Top violations worth fixing
   - Your own reasoning on what should be addressed first and why
   - Any files that couldn't be read (binary, permissions, etc)
   - Do not present a checklist or questionnaire — discuss with the user, make a case, ask what they think.
   - **Complete when**: every violation category was presented, the user understood your reasoning, and a path forward was agreed.

## Completion criterion

Every file in scope has been combed and the user has acted on or dismissed the results.
