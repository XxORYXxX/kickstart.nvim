-- ============================================================
-- SECTION 20: LUA / NEOVIM DEBUGGING -- one-small-step-for-vimkind (osv)
-- Same nvim-dap infra as everything else above. Specifically useful given
-- how deep you are in Niri/Caelestia/this-very-config work: lets you set
-- breakpoints in your own Neovim config or any installed plugin's Lua and
-- step through it live instead of vim.print()-debugging.
-- ============================================================

local gh = require('oryx.util').gh
local ensure_dap_core = require('oryx.debug').ensure_dap_core

local osv_loaded = false
local function ensure_osv()
  if osv_loaded then return end
  osv_loaded = true
  ensure_dap_core()
  vim.pack.add { gh 'jbyuki/one-small-step-for-vimkind' }
  local dap = require 'dap'
  dap.adapters.nlua = function(callback, config) callback { type = 'server', host = config.host or '127.0.0.1', port = config.port or 8086 } end
  dap.configurations.lua = {
    {
      type = 'nlua',
      request = 'attach',
      name = 'Attach to running Neovim instance',
      host = '127.0.0.1',
      port = 8086,
    },
  }
end

-- Loads on FileType lua (the common case: editing this config or a
-- plugin), but <leader>dl also self-loads on first use, so pressing it
-- from a non-Lua buffer (e.g. wanting to attach to a different running
-- Neovim instance) still works.
vim.api.nvim_create_autocmd('FileType', { pattern = 'lua', once = true, callback = ensure_osv })
-- Run this FIRST (in the Neovim instance/buffer you actually want to
-- debug) to start the debug server, then <F5> to attach to it.
vim.keymap.set('n', '<leader>dl', function()
  ensure_osv()
  require('osv').launch { port = 8086 }
end, { desc = '[D]ebug: [L]aunch osv server (Lua)' })
