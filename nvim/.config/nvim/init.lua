-- Vanilla Neovim plus diffview.nvim. The plugin is cloned into the data
-- directory on first start, so ordinary startup writes nothing into this repo.

local function ensure_diffview()
  local dest = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "diffview", "start", "diffview.nvim")
  if vim.uv.fs_stat(dest) then
    return dest
  end
  vim.fn.mkdir(vim.fs.dirname(dest), "p")
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/sindrets/diffview.nvim.git",
    dest,
  })
  if vim.v.shell_error ~= 0 then
    vim.fn.delete(dest, "rf")
    error("Failed to clone diffview.nvim:\n" .. out)
  end
  return dest
end

ensure_diffview()
-- Packages load after init.lua; packadd puts the plugin on rtp now so setup can run.
vim.cmd.packadd("diffview.nvim")

-- The branch against its merge base with the default branch, committed or not. Diffview lists no
-- untracked files against a commit, so a new file shows once it is added.
local function branch_diff()
  local default_branch = vim.fn.systemlist({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" })[1]
  local base = vim.fn.systemlist({ "git", "merge-base", default_branch, "HEAD" })[1]
  if vim.v.shell_error ~= 0 then
    vim.notify("BranchDiff: no merge base with origin/HEAD", vim.log.levels.ERROR)
    return
  end
  vim.cmd.DiffviewOpen(base)
end

-- Diffview only watches the git index, so edits from an agent in another pane would not show.
-- A watch on the worktree reloads changed buffers and refreshes the file list instead.
local worktree_watch = nil

local function watch_worktree()
  local root = vim.fs.root(0, ".git")
  if worktree_watch or not root then
    return
  end
  local debounce = assert(vim.uv.new_timer())
  worktree_watch = assert(vim.uv.new_fs_event())
  worktree_watch:start(root, { recursive = true }, function(_, filename)
    if not filename or filename:match("^%.git") or filename:match("node_modules") then
      return
    end
    debounce:start(300, 0, vim.schedule_wrap(function()
      vim.cmd.checktime()
      pcall(vim.cmd.DiffviewRefresh)
    end))
  end)
end

local function unwatch_worktree()
  if not worktree_watch then
    return
  end
  worktree_watch:stop()
  worktree_watch = nil
end

require("diffview").setup({
  -- Wide enough for the monorepo's deep paths.
  file_panel = { win_config = { position = "left", width = 50 } },
  -- nvim-web-devicons is not installed; skip the missing-icons warning.
  use_icons = false,
  hooks = { view_opened = watch_worktree, view_closed = unwatch_worktree },
})

vim.api.nvim_create_user_command("BranchDiff", branch_diff, { desc = "Diff the branch against its merge base" })

-- Plain `nvim` in a repository starts on the branch diff.
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() > 0 or not vim.fs.root(0, ".git") then
      return
    end
    branch_diff()
    vim.cmd.tabonly()
  end,
})

vim.keymap.set("n", "<leader>gv", branch_diff, { desc = "Branch diff (Diffview)" })
vim.keymap.set("n", "<leader>gV", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" })
