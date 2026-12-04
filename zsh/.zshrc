#!/usr/bin/env zsh

bindkey -v
bindkey '^f' autosuggest-accept
# https://github.com/spaceship-prompt/spaceship-prompt/issues/91#issuecomment-327996599
bindkey "^?" backward-delete-char

zstyle ':zim:zmodule' use 'degit'

ZIM_HOME=~/.zim

# Download zimfw plugin manager if missing.
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  curl -fsSL --create-dirs -o ${ZIM_HOME}/zimfw.zsh \
      https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
fi

# Install missing modules, and update ${ZIM_HOME}/init.zsh if missing or outdated.
if [[ ! ${ZIM_HOME}/init.zsh -nt ${ZDOTDIR:-${HOME}}/.zimrc ]]; then
  source ${ZIM_HOME}/zimfw.zsh init -q
fi

# Grok completions must be on fpath before zim's completion module runs compinit.
fpath=($HOME/.grok/completions/zsh $fpath)

# Initialize modules.
source ${ZIM_HOME}/init.zsh

export EDITOR="hx"

# Fork `tool init` only when that binary is newer than the cached script.
zsh-cached-init() {
  local bin=$1 cache=$2 src
  shift 2
  src=${commands[$bin]-$(whence -p "$bin")}
  [[ -n $src ]] || return 0
  if [[ ! -s $cache || $src -nt $cache ]]; then
    mkdir -p -- "${cache:h}"
    "$@" >| "$cache" || { rm -f -- "$cache"; return 1 }
  fi
  source "$cache"
}

zsh-cached-init fzf $HOME/.cache/zsh/fzf.zsh fzf --zsh
eval "$(starship init zsh)"
zsh-cached-init direnv $HOME/.cache/zsh/direnv.zsh direnv hook zsh

# fnm is activated in .zshenv, which every zsh reads.
zsh-cached-init zoxide $HOME/.cache/zsh/zoxide.zsh zoxide init zsh

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

export PATH="$HOME/.dbt/bin:$PATH"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
# dbt Fusion extension
alias dbtf="$HOME/.local/bin/dbt"

zsh-cached-init wt $HOME/.cache/zsh/wt.zsh wt config shell init zsh
unfunction zsh-cached-init

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
# <<< grok installer <<<
