-- ============================================================
-- SECTION 35: FINAL QoL + CONFIG MAINTENANCE
-- Quick LSP panel (<leader>l), inlay hints on by default in Rust, and
-- the auto-maintenance commands: :ConfigStats (how much all this weighs),
-- :ConfigEdit / :ConfigReload, and :PackUpdate.
-- ============================================================

local startup_ms = require('oryx.util').startup_ms

-- nvim-lspconfig lives in `opt` and, under vim.pack, its plugin file
-- (which registers :LspInfo/:LspLog/:LspRestart) never auto-loads, so the
-- <leader>l* keymaps below would point at missing commands. Register them
-- natively with the 0.12 API, unless another plugin already did.
local function lsp_command(name, fn, desc, opts)
  if vim.fn.exists(':' .. name) == 0 then vim.api.nvim_create_user_command(name, fn, vim.tbl_extend('force', opts or {}, { desc = desc })) end
end

-- Unique names of the currently active clients (several buffers can share
-- one server, and enable/disable works per server name, not per client).
local function active_server_names()
  local seen, names = {}, {}
  for _, client in ipairs(vim.lsp.get_clients()) do
    if not seen[client.name] then
      seen[client.name] = true
      names[#names + 1] = client.name
    end
  end
  return names
end

lsp_command('LspInfo', 'checkhealth vim.lsp', 'LSP info on attached servers')

lsp_command('LspLog', function() vim.cmd('tabnew ' .. vim.fn.fnameescape(vim.lsp.log.get_filename())) end, 'Open the Nvim LSP client log')

lsp_command(
  'LspRestart',
  function(opts)
    local names = opts.fargs[1] and { opts.fargs[1] } or active_server_names()
    if #names == 0 then
      vim.notify('LspRestart: no active language clients', vim.log.levels.WARN)
      return
    end
    for _, name in ipairs(names) do
      vim.lsp.enable(name, false)
    end
    vim.defer_fn(function()
      for _, name in ipairs(names) do
        vim.lsp.enable(name)
      end
    end, 500)
  end,
  'Restart language client(s) (default: all active)',
  {
    nargs = '?',
    complete = function(arg)
      return vim.tbl_filter(function(name) return vim.startswith(name, arg) end, active_server_names())
    end,
  }
)

-- ============ <leader>l: panel LSP + LaTeX ============
-- The real LSP keymaps live in gr* (grd/grr/gri... via the
-- LspAttach of Section 6); this group is the "server operation"
-- part: info, restart (for when a server goes zombie -- julials and
-- kotlin_language_server are the usual suspects) and log.
vim.keymap.set('n', '<leader>li', '<cmd>LspInfo<cr>', { desc = '[L]SP: [I]nfo on attached servers' })
vim.keymap.set('n', '<leader>lr', '<cmd>LspRestart<cr>', { desc = '[L]SP: [R]estart the buffer servers' })
vim.keymap.set('n', '<leader>ll', '<cmd>LspLog<cr>', { desc = '[L]SP: open the [L]og' })
-- <leader>lb / <leader>lf (LaTeX build/forward) are defined in
-- Section 28, only in tex buffers.

-- ============ Inlay hints: ON by default in Rust ============
-- <leader>th (Section 6) turns them off on the fly. On by default
-- ONLY for rust_analyzer: its type/parameter hints are the selling
-- point of rust-analyzer over any IDE, and they take little room.
-- The other servers stay off (clangd in particular saturates in C++):
-- if you want another language with hints on, add its client.name to the if.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('inlay-defaults', { clear = true }),
  desc = 'Inlay hints ON by default for rust_analyzer',
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client.name == 'rust_analyzer' then vim.lsp.inlay_hint.enable(true, { bufnr = event.buf }) end
  end,
})

-- ============ :ConfigStats -- how much all this weighs ============
vim.api.nvim_create_user_command('ConfigStats', function()
  local ms = startup_ms()

  -- vim.pack exposes no listing API; plugins live in
  -- stdpath(data)/site/pack/*/opt/*/ -- directories are counted.
  local pack_base = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'pack')
  local plugin_dirs = vim.fn.glob(vim.fs.joinpath(pack_base, '*', 'opt', '*'), true, true)

  -- Installed parsers (nvim-treesitter is always loaded -- Section 12).
  local parsers = {}
  pcall(function() parsers = require('nvim-treesitter').get_installed 'parsers' end)

  local clients = vim.lsp.get_clients()

  local chunks = {
    { 'Config status\n\n', 'Title' },
    { string.format('  startup:      %.0f ms\n', ms), ms < 150 and 'DiagnosticOk' or 'DiagnosticWarn' },
    { string.format('  plugins:      %d (vim.pack)\n', #plugin_dirs), 'Normal' },
    { string.format('  TS parsers:  %d installed\n', #parsers), 'Normal' },
    { string.format('  Live LSPs:    %d in this session\n\n', #clients), 'Normal' },
    { '  :LangSupport        matrix of the 39 languages\n', 'Comment' },
    { '  :CheckExternalDeps missing external binaries\n', 'Comment' },
    { '  :lua vim.pack.update()  update plugins\n', 'Comment' },
  }
  vim.api.nvim_echo(chunks, true, {})
end, { desc = 'Config metrics: startup, plugins, parsers, LSPs' })

-- ============ :ConfigEdit / :ConfigReload ============
-- :ConfigEdit opens init.lua (the list of sections); :ConfigEdit lsp
-- opens the section whose file name contains "lsp" (tab-completes).
local function section_files() return vim.fn.globpath(vim.fn.stdpath 'config' .. '/lua/oryx/sections', '*.lua', false, true) end

vim.api.nvim_create_user_command('ConfigEdit', function(opts)
  if opts.args == '' then return vim.cmd.edit(vim.fn.stdpath 'config' .. '/init.lua') end
  for _, file in ipairs(section_files()) do
    if vim.fs.basename(file):find(opts.args, 1, true) then return vim.cmd.edit(file) end
  end
  vim.notify('ConfigEdit: no section matches "' .. opts.args .. '"', vim.log.levels.WARN)
end, {
  nargs = '?',
  desc = 'Open init.lua, or the config section matching the argument',
  complete = function(lead)
    local names = vim.tbl_map(function(file) return vim.fn.fnamemodify(file, ':t:r') end, section_files())
    return vim.tbl_filter(function(name) return name:find(lead, 1, true) ~= nil end, names)
  end,
})

-- Re-load the config WHILE RUNNING. Full honesty: vim.pack.add is
-- idempotent (re-add = no-op) and augroups with clear=true regenerate
-- cleanly, BUT autocmds created WITHOUT a group do duplicate (several
-- FileType in this config). For iterating a small change it is fine;
-- for anything serious: :ConfigEdit + restart. Not a wrecking ball.
vim.api.nvim_create_user_command('ConfigReload', function()
  -- Sections are modules: forget them so init.lua runs them again.
  for name in pairs(package.loaded) do
    if name:match '^oryx%.' and name ~= 'oryx.util' then package.loaded[name] = nil end
  end
  local ok, err = pcall(vim.cmd.source, vim.fn.stdpath 'config' .. '/init.lua')
  if ok then
    vim.notify 'Config reloaded (caveat: some autocmds get duplicated; restart for serious changes)'
  else
    vim.notify('ConfigReload failed: ' .. tostring(err), vim.log.levels.ERROR)
  end
end, { desc = 'Hot-reload the config (with caveats)' })

-- ============ :PackUpdate ============
-- vim.pack.update() already reports what it does on its own; this only
-- adds an initial notice so you know it started (on slow machines the
-- download takes a while and without feedback it looks frozen).
vim.api.nvim_create_user_command('PackUpdate', function()
  vim.notify 'Actualizando plugins (vim.pack.update)...'
  vim.pack.update()
end, { desc = 'Update every plugin (shortcut for :lua vim.pack.update())' })
