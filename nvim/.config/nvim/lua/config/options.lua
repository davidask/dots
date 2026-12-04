-- Loaded by LazyVim; see https://www.lazyvim.org/configuration/general

-- Start on the macOS appearance, which sync-theme follows from then on. Neovim's own guess asks the
-- terminal, and inside zellij that answer does not track macOS; setting the option here stops it.
if vim.fn.has("mac") == 1 then
  vim.fn.system({ "defaults", "read", "-g", "AppleInterfaceStyle" })
  vim.o.background = vim.v.shell_error == 0 and "dark" or "light"
end
