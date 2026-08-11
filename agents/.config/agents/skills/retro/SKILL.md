---
description: End-of-session retro — capture lasting rules and record them in the nearest AGENTS.md.
disable-model-invocation: true
name: retro
---

Run a **retro** at the end of a session to capture **rules** — improvements that increase precision for future sessions. Four targets:

- **Local** — nearest existing `AGENTS.md` walking up from the changed files. Covers subtree-specific conventions, patterns, gotchas.
- **Root** (`<workspace>/AGENTS.md`): fallback when no specialized `AGENTS.md` exists. Covers workspace-wide conventions.
- **New** — propose creating `<subtree>/AGENTS.md` when rules are specific to a subtree that lacks one.
- **Pair** (`~/.dotfiles/agents/.config/agents/AGENTS.md`): how we work together — communication style, workflow preferences, process improvements.

## Steps

1. **Review the session** — scan the conversation and changes. Identify rules that would increase precision in future sessions. Exclude one-off fixes or things we just implemented — only what's worth preserving. **Done when** session reviewed and candidate rules identified.

2. **Find the most specialized AGENTS.md**: for each modified file, walk up the directory tree looking for an `AGENTS.md`. The deepest match relative to each file wins. If all files point to the root or no file-specific AGENTS.md exists, use `<workspace>/AGENTS.md`. If a rule is specific to a subtree that doesn't have its own `AGENTS.md` yet, note that too — you'll offer to create one. **Done when** nearest AGENTS.md identified for each modified file, and any candidate subtree identified.

3. **For each rule**, tell the user what you found and ask:
   - **Local** (the nearest AGENTS.md path), **Root**, or **Pair**?
   - **New** — `<subtree>/AGENTS.md` if the rule is specific to a subtree that lacks its own AGENTS.md.
   - Which section does it belong in (or should a new section be created)?

4. **Write the rule** — if the target is **New**, create the file with a `# Agent Instructions for <subtree>` header and the rule under an appropriate section. Otherwise, append to the existing AGENTS.md using its format and section structure. If no section fits, create one.

5. **Confirm** — show what was written and verify the user is satisfied. If rejected, amend or discard.

## Completion criterion

Every identified rule has been offered to the user and written to the correct AGENTS.md (or the user confirmed nothing is worth recording).
