---
name: isolate
description: Fork current work into a separate worktree via worktrunk without touching the current session.
disable-model-invocation: true
---

Isolate spawns a parallel worktree so this session stays untouched.

## Steps

1. **Track the work** — check the repo's workflow constraints (AGENTS.md). If it requires a tracking issue before branching (e.g. Linear), create one per that repo's own skills/rules and capture its `gitBranchName`. If an issue already exists for this work, reuse its `gitBranchName`. **Done when** the work is tracked per repo convention and a `gitBranchName` is captured (or the repo has no such requirement).

2. **Get the branch name** — use the issue's `gitBranchName` from step 1. If the user has no issue, ask; if they give a description, derive a branch name (sluggish, no prefix). **Done when** branch name captured.

3. **Stash dirty changes** — check `git status --short`. Worktree creation needs a clean checkout, so if the tree is dirty, stash the changes first: `git stash push -u -m "isolate: <branch>"`. Capture the stash label. **Done when** working tree is clean (or it was already clean).

4. **Create the worktree** — run `wt switch --create <branch> --format json`. Capture the worktree `path` from JSON output. **Done when** worktree exists and path captured.

5. **Move changes over** — if a stash was created in step 3, apply it in the new worktree: `git stash apply "stash@{0}"` (or `stash^{/<branch>}`). **Done when** the changes exist in the worktree and this session's tree is still clean.

6. **Set marker** — `wt config state marker set "🔄" --branch <branch>`. **Done when** marker confirmed.

7. **Report** — give the user the worktree path and tell them to move the session there with the opencode TUI `/move` command (relocates the current session's working directory to the worktree). The agent cannot run `/move` itself. This session is isolated — nothing changed here. **Done when** user told.
