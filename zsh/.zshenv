
if [[ "$(uname)" == "Darwin" ]]; then
  alias tdm="$HOME/.dotfiles/toggle-darkmode.sh"
  alias killport='f() { kill $(lsof -t -i:$1) };f'

  if [[ "$(uname -m)" == "arm64" ]]; then
    export PATH="/opt/homebrew/bin:$PATH"
    export PATH="/opt/homebrew/sbin:$PATH"
    export PATH="/opt/homebrew/opt/llvm/bin:$PATH"
  fi

  export PATH="$HOME/.cargo/bin:$PATH"
  export PATH="$HOME/.dotfiles/bin:$PATH"

  # Activate fnm in all zsh shells (interactive and non-interactive/agent),
  # so the `.node-version` file is respected ahead of Homebrew's node.
  if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env --use-on-cd)"
  fi
fi
. "$HOME/.cargo/env"
