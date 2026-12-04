-- Worktree listing for maki, straight from `git worktree list --porcelain`.
--
-- Read-only by design. Nothing here moves maki: its directory is the directory
-- of the zellij pane it runs in, so entering another worktree is shell work
-- the model runs.

local TIMEOUT_MS = 15000

local function is_within(path, parent)
  return path == parent or path:sub(1, #parent + 1) == parent .. "/"
end

maki.api.register_tool({
  name = "list_worktrees",
  description = "List the git worktrees of the current repository with their branches and paths. "
    .. "The current worktree is marked with ●.",
  kind = "git",
  schema = { type = "object", properties = {} },
  handler = function()
    local id = maki.fn.jobstart({ "git", "worktree", "list", "--porcelain" }, { scope = "plugin" })
    local result = maki.fn.jobwait(id, TIMEOUT_MS)
    if not result then
      maki.log.warn("worktrees: git timed out")
      return { llm_output = "error: git timed out", is_error = true }
    end
    if result.exit_code ~= 0 then
      local err = (result.stderr or ""):gsub("%s+$", "")
      if err == "" then
        err = "git worktree list exited " .. result.exit_code
      end
      maki.log.warn("worktrees: " .. err)
      return { llm_output = "error: " .. err, is_error = true }
    end

    -- `worktree`, `HEAD` and `branch` repeat once per worktree, in blocks.
    local entries = {}
    local entry = nil
    for line in (result.stdout or ""):gmatch("[^\n]+") do
      local key, value = line:match("^(%S+)%s*(.*)$")
      if key == "worktree" then
        entry = { path = value }
        entries[#entries + 1] = entry
      elseif entry and key == "branch" then
        entry.branch = (value:gsub("^refs/heads/", ""))
      elseif entry and key == "detached" then
        entry.branch = "(detached)"
      end
    end

    if #entries == 0 then
      return { llm_output = "error: no worktrees reported", is_error = true }
    end

    local cwd = maki.uv.cwd()
    local lines = {}
    for i, item in ipairs(entries) do
      lines[i] = (cwd and is_within(cwd, item.path) and "● " or "  ")
        .. (item.branch or "(unknown)")
        .. "   "
        .. item.path
    end
    return { llm_output = table.concat(lines, "\n") }
  end,
})
