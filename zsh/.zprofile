# Added by OrbStack: command-line tools and integration.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# macOS's system login profile (path_helper) can reorder PATH after .zshenv.
# Put fnm's dir back in front. Do not eval `fnm env` again: that makes a
# second multishell dir for the same shell.
if [[ -n "${FNM_MULTISHELL_PATH:-}" ]]; then
  export PATH="$FNM_MULTISHELL_PATH/bin:$PATH"
fi


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"
