# Agent Instructions for davidask/.dotfiles

This repository uses [GNU Stow](https://www.gnu.org/software/stow/) to manage dotfiles.

## Management & Setup
- **Bootstrap**: Run `./bootstrap` on macOS (ensures Command Line Tools + Homebrew) or Linux (ensures Linuxbrew) plus `stow`, then links/restows all components. NEVER manually symlink files.
- **Dependencies**: Run `./install` after `./bootstrap` to sync Homebrew dependencies (needs `~/.Brewfile`, which `bootstrap` links).
- **Brewfile**: When installing anything via Homebrew, ask the user if it should be added to `brew/.Brewfile`.
- **Grok Build**: Stow package `grok` → `~/.grok/config.toml` (settings only). Never stow `auth.json`, credentials, or sessions. Theme sync via `bin/sync-grok-theme` (keeps `theme = "auto"`).

## Constraints
- **Path Resolution**: Files in the repo are often nested (e.g., `nvim/.config/nvim/init.lua` is linked to `~/.config/nvim/init.lua`). Always check target paths relative to `$HOME`.
- **Scripts**: Prefer binary scripts in `bin/` for specialized tasks over manual tool execution.
- **Git**: Never commit autonomously; always ask the user for confirmation before performing git commit operations.
