
# Keep PATH free of duplicates; nested shells re-prepend the same dirs.
typeset -U path PATH

if [[ "$(uname)" == "Darwin" ]]; then
  alias tdm="$HOME/.dotfiles/bin/toggle-appearance"
  alias killport='f() { kill $(lsof -t -i:$1) };f'

  if [[ "$(uname -m)" == "arm64" ]]; then
    export PATH="/opt/homebrew/bin:$PATH"
    export PATH="/opt/homebrew/sbin:$PATH"
    export PATH="/opt/homebrew/opt/llvm/bin:$PATH"
  fi

  export PATH="$HOME/.dotfiles/bin:$PATH"

  # macOS $TMPDIR is long; zellij's default socket path then passes the
  # 103-byte limit on long session names (worktree branch names).
  export ZELLIJ_SOCKET_DIR="/tmp/zellij-$UID"

  # Activate fnm in all zsh shells (interactive and non-interactive/agent),
  # so the `.node-version` file is respected ahead of Homebrew's node.
  # This is the only `fnm env` in the startup files: each eval makes a new
  # multishell dir, and more than one only bloats PATH.
  #
  # --use-on-cd stays out of non-interactive shells. Agents (Claude Code)
  # replay a PATH snapshot after .zshenv, which drops the fresh
  # FNM_MULTISHELL_PATH from PATH. The chpwd hook then calls `fnm use`, which
  # warns "The current Node.js path is not on your PATH environment variable"
  # on every directory change and cannot switch the version anyway.
  if command -v fnm >/dev/null 2>&1; then
    if [[ -o interactive ]]; then
      eval "$(fnm env --use-on-cd --shell zsh)"
    else
      eval "$(fnm env --shell zsh)"
    fi
  fi
fi
. "$HOME/.cargo/env"

# GitHub MCP (maki expands ${GITHUB_TOKEN} in mcp.toml headers).
# `gh auth token` reads the keychain (~20ms). Keep the value for 12 hours.
# A re-login updates hosts.yml and drops the cache immediately.
# ponytail: 12h stale token; delete ~/.cache/zsh/github-token to see a revoke sooner.
if [[ -z ${GITHUB_TOKEN:-} ]] && command -v gh >/dev/null 2>&1; then
  () {
    local cache=$HOME/.cache/zsh/github-token
    local stamp=$HOME/.config/gh/hosts.yml
    local -a fresh=($cache(Nmh-12))
    if [[ -s $cache && ! $stamp -nt $cache && -n $fresh ]]; then
      GITHUB_TOKEN=$(<$cache)
    else
      GITHUB_TOKEN=$(gh auth token 2>/dev/null) || return
      mkdir -p -- ${cache:h}
      (umask 077; print -r -- "$GITHUB_TOKEN" >| $cache)
    fi
    export GITHUB_TOKEN
  }
fi
