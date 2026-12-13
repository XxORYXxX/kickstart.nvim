-- ============================================================
-- SECTION 45: :ConfigHealth -- the full checkup of the whole config
-- :CheckExternalDeps (Section 21) looks at binaries; :ConfigStats (35) gives
-- metrics. This is the third one and it looks at whether the WHOLE
-- building is healthy: the versions of the runtimes that feed Mason,
-- the clipboard, parsers, LSPs defined-vs-attached, installed plugins
-- and the file itself. The result lands in a buffer with the
-- 'checkhealth' filetype -- the SAME highlighting used by native
-- :checkhealth (green OK, red ERROR), without inventing anything new.
--
--   :ConfigHealth   -- opens the report in a vertical split
-- ============================================================

local startup_ms = require('oryx.util').startup_ms

---Runs `bin --version` (or a custom cmd) and returns the first line.
---@param bin string
---@param arg? string
---@return string
local function bin_version(bin, arg)
  local res = vim.system({ bin, arg or '--version' }, { text = true }):wait()
  local out = (res.code == 0 and (res.stdout or '') or ''):gsub('[\r\n].*$', '')
  return out ~= '' and out or '(no output)'
end

---Report line. ok=true/false/nil(warning).
---@param lines string[]
---@param label string
---@param value string
---@param ok boolean|nil
local function report(lines, label, value, ok)
  local mark = ' - **OK**      '
  if ok == false then
    mark = ' - **ERROR**   '
  elseif ok == nil then
    mark = ' - **NOTA**    '
  end
  table.insert(lines, ('%s%-22s %s'):format(mark, label, value))
end

vim.api.nvim_create_user_command('ConfigHealth', function()
  local lines = {}

  -- ===== Neovim =====
  table.insert(lines, '## Neovim')
  local ver = vim.version()
  local nvim_ok = ver.major == 0 and ver.minor >= 12 or ver.major > 0
  report(lines, 'version:', tostring(ver), nvim_ok and true or false)
  if not nvim_ok then table.insert(lines, "   vim.pack (this config's package manager) requires 0.12+") end
  report(
    lines,
    'clipboard:',
    vim.o.clipboard == 'unnamedplus' and 'unnamedplus (OS sync active, Section 1)' or vim.o.clipboard,
    vim.o.clipboard == 'unnamedplus' and true or nil
  )
  local cb = vim.g.clipboard
  report(lines, 'clipboard provider:', type(cb) == 'table' and cb.name or '(Nvim auto-detect)', nil)
  report(lines, 'clipboard focus-sync (yanky):', 'off -- a hung clipboard cannot freeze focus switches ', nil)
  report(lines, 'persistent undo:', vim.o.undofile and 'on' or 'OFF', vim.o.undofile)

  -- ===== External runtimes (the ones Mason needs underneath) =====
  table.insert(lines, '')
  table.insert(lines, '## External runtimes')
  -- node feeds half of Mason's LSPs (ts_ls, eslint, html,
  -- cssls, angularls, svlangserver...); python3, jdtls's wrapper.
  for _, bin in ipairs { 'node', 'python3', 'git', 'rg', 'make' } do
    if vim.fn.executable(bin) == 1 then
      report(lines, bin .. ':', bin_version(bin), true)
    else
      report(lines, bin .. ':', 'not found', false)
    end
  end
  if vim.fn.executable 'node' == 0 then table.insert(lines, "   without node, ~10 Mason LSPs won't start (see :CheckExternalDeps)") end
  -- Optional tools (they block nothing): an informative report
  -- of the ones feeding specific features of this config.
  local optional = {
    { 'lazygit', '<leader>gg (Section 17)' },
    { 'zathura', ':TexlabForward (Section 28)' },
    { 'tectonic', ':TexlabBuild + snacks.image math' },
    { 'magick', 'snacks.image -- images' },
    { 'sqlite3', ':DBUI against sqlite databases' },
    { 'tree-sitter', 'community parsers (Section 12)' },
  }
  for _, tool in ipairs(optional) do
    local has = vim.fn.executable(tool[1]) == 1
    report(lines, tool[1] .. ':', has and 'present -- ' .. tool[2] or 'not installed -- ' .. tool[2], has and true or nil)
  end

  -- ===== Plugins / parsers / LSP =====
  table.insert(lines, '')
  table.insert(lines, '## Ecosystem')
  local pack_base = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'pack')
  local plugin_dirs = vim.fn.glob(vim.fs.joinpath(pack_base, '*', 'opt', '*'), true, true)
  report(lines, 'plugins:', ('%d in vim.pack'):format(#plugin_dirs), #plugin_dirs > 0)

  local parsers_ok = pcall(function()
    local installed = require('nvim-treesitter').get_installed 'parsers'
    report(lines, 'TS parsers:', ('%d installed'):format(#installed), #installed >= 20 and true or nil)
    -- The community ones of Section 12: if any is missing, highlighting
    -- fails silently. bqn/qsharp/lean via TSUpdate + :TSInstall;
    -- mojo cannot come from there (the grammar does not declare its C++
    -- external scanner and `tree-sitter build` dies at the link) -- its
    -- .so is compiled by nvim-setup.sh.
    for _, name in ipairs { 'bqn', 'qsharp', 'lean' } do
      if not vim.tbl_contains(installed, name) then report(lines, 'parser ' .. name .. ':', 'NOT installed (register + :TSInstall)', false) end
    end
    if not vim.tbl_contains(installed, 'mojo') then report(lines, 'parser mojo:', 'NOT installed (built by nvim-setup.sh)', false) end
  end)
  if not parsers_ok then report(lines, 'TS parsers:', 'nvim-treesitter failed to load', false) end

  local mason_bin = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'bin')
  local mason_bins = vim.fn.glob(vim.fs.joinpath(mason_bin, '*'), true, true)
  report(lines, 'Mason:', ('%d executables installed'):format(#mason_bins), #mason_bins > 0 and true or nil)

  -- LSP: how many servers are DEFINED by Section 6 vs how many are
  -- alive in THIS session (zero is normal on an empty dashboard).
  local attached = vim.lsp.get_clients()
  local attached_names = {}
  for _, c in ipairs(attached) do
    table.insert(attached_names, c.name)
  end
  report(lines, 'Live LSPs:', #attached > 0 and table.concat(attached_names, ', ') or 'none in this session', nil)

  -- ===== The config itself =====
  table.insert(lines, '')
  table.insert(lines, '## This config')
  local files = require('oryx.util').config_files()
  local nlines, bytes = 0, 0
  for _, file in ipairs(files) do
    local stat = vim.uv.fs_stat(file)
    if stat then
      bytes = bytes + stat.size
      nlines = nlines + #vim.fn.readfile(file)
    end
  end
  report(lines, 'Lua files:', ('%d files / %d lines / %.0f KB'):format(#files, nlines, bytes / 1024), true)
  local ms = startup_ms()
  report(lines, 'startup:', ('%.0f ms until :ConfigHealth ran'):format(ms), ms < 200 and true or nil)

  -- ===== Honest notes (state of things worth keeping in sight) =====
  table.insert(lines, '')
  table.insert(lines, '## Notes')
  table.insert(lines, ' - format-on-save: ' .. (vim.g.disable_autoformat and 'OFF (<leader>uf to re-enable)' or 'active'))
  table.insert(lines, ' - relativenumber: ' .. (vim.o.relativenumber and 'on (<leader>tr)' or 'off'))
  table.insert(lines, ' - :ConfigReload duplicates some autocmds (no group) -- restart for serious changes')
  table.insert(lines, ' - Missing system binaries: :CheckExternalDeps')
  table.insert(lines, ' - Per-language support: :LangSupport   -   :checkhealth for the native diagnostics')

  -- ===== Render in a split with checkhealth highlighting =====
  vim.cmd 'vsplit'
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_name(buf, 'ConfigHealth')
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = 'checkhealth'
end, { desc = 'Full config health check: runtimes, parsers, LSPs, plugins' })
