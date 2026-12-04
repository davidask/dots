# Agent Instructions for davidask/.dotfiles

This repository uses [GNU Stow](https://www.gnu.org/software/stow/) to manage dotfiles.

## Setup
Clone the repo to `~/.dotfiles`, then:

1. Run `./bootstrap`. It installs the Command Line Tools on macOS, Homebrew on macOS or Linux, and `stow`, then restows every package. The package list is `STOW_FOLDERS` in `bootstrap`. Done when those packages are linked under `$HOME`.
2. Run `./install`. It runs `brew bundle` against `~/.Brewfile` (linked by bootstrap), then installs the fzf bindings, codegraph, and fx. Done when `brew bundle` exits 0.

`./bootstrap` is the one command that passes `--adopt`, and only so a fresh machine can take an existing file such as `~/.zshrc` into the package. Link with stow. After that first run, restow without `--adopt`.

## Management
- **Brewfile**: When installing anything via Homebrew, ask the user if it should be added to `brew/.Brewfile`.
- **Agents**: Package `agents` is `~/.config/agents`. Global instructions are `~/.config/agents/AGENTS.md`. Package `claude` points `~/.claude/CLAUDE.md` and `~/.claude/skills` at that tree. Claude Code reads skills from `~/.claude/skills`.
- **Third-party skills**: Install with `npx skills add <owner/repo> --skill <name> -g -y --copy -a universal`. Copy the new directory from `~/.agents/skills/` into `agents/.config/agents/skills/`, then run `stow --restow agents`. Homemade skills are written in that same directory. Leave employer skills untracked: `bin/link-synced-claude-skills` refreshes their local links, and `.gitignore` keeps the bodies out of the public repo.
- **Rex**: `rex/setup.sh` checks for Rex.app, links the Rex Server CLI as `~/.local/bin/rexctl` (do not call bare `rex`; on macOS that can open the GUI app and hang), and runs `skill setup`. `bin/dots-sync` pulls, relinks, and runs that script. If the CLI is missing, open the Rex app once (https://superlogical.com/rex).
- **OpenCode**: Package `opencode` links `~/.config/opencode` (`cli.json`, `themes/grok.json`, and `opencode.json` with the Browse MCP server). `opencode/setup.sh` installs the OpenCode CLI to `~/.opencode/bin` (without editing shell rc), links it as `~/.local/bin/opencode`, and installs Browse to `~/.local/bin/browse`. `bin/dots-sync` runs that script. Sign-in (`opencode auth login`) and pairing the Browse Chrome extension are done once in the user's Terminal and browser, not by the sync. Use `browse pair` to pair; avoid re-running `browse install`, which rewrites the shared `opencode.json` with a machine-specific path. `setup.sh` also writes `~/.opencode/env` (a per-user Browse relay port) and `~/.local/bin/browse-mcp`, so two users on one Mac do not share port 19988.
- **Scripts**: `bin/` is on `PATH` via `.zshenv` as `~/.dotfiles/bin`. It is not a stow package.

## Worktrees
- **Lifecycle**: worktrunk (`wt`) manages worktrees, one per branch, as siblings of the repo at `<repo>.<branch>`; its config is `worktrunk/.config/worktrunk/config.toml`. The main worktree (the original checkout) stays on `master`; `wt` creates linked worktrees.

## Constraints
- **Path Resolution**: Files in the repo are often nested (e.g., `helix/.config/helix/config.toml` is linked to `~/.config/helix/config.toml`). Always check target paths relative to `$HOME`.
- **Themes**: `bin/sync-theme [target...]` writes every tool's theme for the current macOS appearance; `bin/sync-appearance` is the wrapper the launchd agents and `toggle-appearance` call.
- **Scripts**: Prefer binary scripts in `bin/` for specialized tasks over manual tool execution.
- **Git**: Never commit autonomously; always ask the user for confirmation before performing git commit operations.
- **Restow after edits**: After editing any stowed file, run `stow --restow <package>` (from the repo root) to relink it into `$HOME`. Do not `--adopt` — it folds the live `~` file (which may hold tool-local rewrites) back into the repo.
