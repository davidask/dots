---
name: zellij-sessions
description: Find, name, or start the zellij session for a piece of work. Use when asked to work on something (look for its session first), when asked for new work, when delegating a task to a new session, when a task's focus becomes clear, or when the focus shifts to new work.
---

A session name is a **label** for the work, so a glance at `zellij list-sessions` says what each session is doing. Confirm you are inside zellij first: `$ZELLIJ` is set. Outside zellij, stop.

## Find

When asked to work on something, read the labels with `zellij list-sessions -n` and match the work against them: issue key first, then topic words.

- On a match, switch to that session with `zellij action switch-session <label>` and name it in one line; the work continues there.
- With no match, do the work here and name this session.

## Name

The default session `home` keeps its name; inside it, stop.

1. Pick the label: a short kebab-case slug of two to four words naming the work. Lead with the issue key when one exists (`dev-7095-org-views`), else the repo and topic (`dotfiles-theme-sync`).
2. Read the live names with `zellij list-sessions -n`. When another session already holds the label, append `-2`.
3. Run `zellij action rename-session <label>`.

Done when `zellij list-sessions -n` lists the label. After a rename, `$ZELLIJ_SESSION_NAME` and the `(current)` marker stay stale, so check by name.

## New work

When asked for new work, the request says what the work is about. Ask for it when it does not.

1. Pick the label from that description as in Name. It names the branch, the worktree and the session.
2. In the current repository, run `wt switch --create <label> --no-cd`. Its output gives the worktree path.
3. Start the session as in Delegate, with no `CLAUDE_TASK`.
4. Run `zellij action switch-session <label>`.

Done when `zellij list-sessions -n` lists the label and you are switched to it.

## Delegate

Start a delegated task's session in the background with the `agent` layout: Neovim full screen on the branch diff, under a floating `claude` pane on the right half that takes its prompt from `CLAUDE_TASK`:

```bash
(cd <worktree> && CLAUDE_TASK="Start work on <task>" zellij attach --create-background <label> options --default-layout agent)
```

Pick `<label>` as in Name. The `cd` sets the pane's directory; `--default-cwd` does not reach a background session.

The session keeps those two panes. Work that needs a command running, such as a dev server, goes in `CLAUDE_TASK`, and that `claude` runs it with its Bash tool's `run_in_background`.

Done when `zellij list-sessions -n` lists the label.
