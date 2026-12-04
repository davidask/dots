-- Loaded by LazyVim; see https://www.lazyvim.org/configuration/general

-- Queue each saved file for Claude. The hook claude/.claude/hooks/nvim-edits reads this file on
-- the next prompt of a session in that project, and it must use the same path.
vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("ClaudeEditQueue", { clear = true }),
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then
      return
    end
    local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":p")
    local state_dir = vim.fn.stdpath("state")
    vim.fn.mkdir(state_dir, "p")
    vim.fn.writefile({ path }, state_dir .. "/edited-files.txt", "a")
  end,
})
