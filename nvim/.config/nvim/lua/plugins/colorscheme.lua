-- GrokNight and GrokDay live in lua/grok; this config's colors/grok.lua loads them.
return {
  { "LazyVim/LazyVim", opts = { colorscheme = "grok" } },
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },
}
