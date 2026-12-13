-- Small helpers shared by the sections in lua/oryx/sections/.
local M = {}

-- Captured when init.lua first requires this module, i.e. before any
-- section runs, so the dashboard and :ConfigStats/:ConfigHealth can
-- report real elapsed startup time (snacks.nvim's own 'startup' section
-- needs lazy.nvim's stats, which don't exist with vim.pack).
M.start_time = vim.uv.hrtime()

local startup_ms ---@type number?
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function() startup_ms = (vim.uv.hrtime() - M.start_time) / 1e6 end,
})

---Milliseconds from loading this config until VimEnter (or until now while
---still starting up). Reports call it instead of measuring "now - start",
---which would grow the longer the session runs.
---@return number
function M.startup_ms() return startup_ms or (vim.uv.hrtime() - M.start_time) / 1e6 end

---Most plugins live on GitHub: `gh 'owner/repo'` builds the URL vim.pack wants.
---@param repo string
---@return string
function M.gh(repo) return 'https://github.com/' .. repo end

---Every Lua file of this config: init.lua first, then lua/oryx/**.
---@return string[]
function M.config_files()
  local root = vim.fn.stdpath 'config'
  local files = { root .. '/init.lua' }
  vim.list_extend(files, vim.fn.globpath(root .. '/lua/oryx', '**/*.lua', false, true))
  return files
end

return M
