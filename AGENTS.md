# Agent Instructions for davidask/.dotfiles

This repository uses [GNU Stow](https://www.gnu.org/software/stow/) to manage dotfiles.

## Management & Setup
- **Bootstrap**: Run `./bootstrap` on macOS (ensures Command Line Tools + Homebrew) or Linux (ensures Linuxbrew) plus `stow`, then links/restows all components. NEVER manually symlink files.
- **Dependencies**: Run `./install` after `./bootstrap` to sync Homebrew dependencies (needs `~/.Brewfile`, which `bootstrap` links).
- **Brewfile**: When installing anything via Homebrew, ask the user if it should be added to `brew/.Brewfile`.
- **Agents**: Claude Code is the harness. Stow package `claude` → `~/.claude/{CLAUDE.md,skills}`, both symlinks into the shared `agents` package. Shared skills and global instructions live in package `agents` → `~/AGENTS.md` plus `~/.config/agents/skills`; `~/.claude/skills` is the path Claude Code reads them from.
- **Third-party skills**: Install with `npx skills add <owner/repo> --skill <name> -g -y --copy -a universal`. Do not hand-copy `SKILL.md` and do not use `--agent '*'` (it scatters copies outside the Stow tree). `-a universal` writes to `~/.agents/skills/`, which is outside the Stow tree, so move the new skill directory to `agents/.config/agents/skills/` and then run `stow --restow agents`. Homemade skills are written in that same directory.

## Worktrees
- **Lifecycle**: worktrunk (`wt`) manages worktrees, one per branch, as siblings of the repo at `<repo>.<branch>`; its config is `worktrunk/.config/worktrunk/config.toml`. The main worktree (the original checkout) stays on `master`; `wt` creates linked worktrees.
- **zellij**: plain `zellij` attaches to the default session `home`, creating it when missing (`session_name` and `attach_to_session` in `config.kdl`). Every other session is named for the work in it, not the worktree; the `zellij-sessions` skill renames it. zellij keeps its built-in layouts; no custom layouts are managed here.

## Constraints
- **Path Resolution**: Files in the repo are often nested (e.g., `helix/.config/helix/config.toml` is linked to `~/.config/helix/config.toml`). Always check target paths relative to `$HOME`.
- **Themes**: `bin/sync-theme [target...]` writes every tool's theme for the current macOS appearance; `bin/sync-appearance` is the wrapper the launchd agents and `toggle-appearance` call.
- **zellij owns `config.kdl`**: zellij rewrites `~/.config/zellij/config.kdl` itself and leaves it read-only, so `chmod u+w` before editing it. `sync-theme` does this.
- **Scripts**: Prefer binary scripts in `bin/` for specialized tasks over manual tool execution.
- **Git**: Never commit autonomously; always ask the user for confirmation before performing git commit operations.
- **Restow after edits**: After editing any stowed file, run `stow --restow <package>` (from the repo root) to relink it into `$HOME`. Do not `--adopt` — it folds the live `~` file (which may hold tool-local rewrites) back into the repo.
