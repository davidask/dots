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

return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    opts = {
      -- Wide enough for the monorepo's deep paths.
      file_panel = { win_config = { position = "left", width = 50 } },
      hooks = { view_opened = watch_worktree, view_closed = unwatch_worktree },
    },
    init = function()
      vim.api.nvim_create_user_command("BranchDiff", branch_diff, { desc = "Diff the branch against its merge base" })
      -- Plain `nvim` in a repository starts on the branch diff, in place of the dashboard.
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          if vim.fn.argc() > 0 or not vim.fs.root(0, ".git") then
            return
          end
          branch_diff()
          vim.cmd.tabonly()
        end,
      })
      -- A background zellij session starts small, which squeezes the panel, and its fixed width then
      -- keeps it squeezed once the session is attached at full size.
      vim.api.nvim_create_autocmd("VimResized", {
        callback = function()
          local view = package.loaded["diffview.lib"] and require("diffview.lib").get_current_view()
          if not view or not view.panel then
            return
          end
          view.panel:resize()
          vim.cmd.wincmd("=")
        end,
      })
    end,
    keys = {
      { "<leader>gv", branch_diff, desc = "Branch diff (Diffview)" },
      { "<leader>gV", "<cmd>DiffviewClose<cr>", desc = "Close Diffview" },
    },
  },
}
