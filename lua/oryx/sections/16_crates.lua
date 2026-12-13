-- ============================================================
-- SECTION 16: RUST EXTRAS -- crates.nvim
-- Lazy: loads the first time you open a Cargo.toml, not on every startup.
-- ============================================================

local gh = require('oryx.util').gh

-- Inline virtual text showing latest/current version next to each
-- dependency in Cargo.toml, plus actions to upgrade them.
-- NOTE: crates.nvim only ships completion sources for nvim-cmp/coq.nvim,
-- not blink.cmp (what you use). Wiring it into the completion menu would
-- need the extra saghen/blink.compat shim for a single source -- not
-- worth the added indirection for what's a secondary feature here. You
-- still get the virtual text and the actions below without it.
local crates_loaded = false
vim.api.nvim_create_autocmd('BufRead', {
  pattern = 'Cargo.toml',
  desc = 'Load crates.nvim + buffer-local keymaps',
  callback = function(event)
    if not crates_loaded then
      crates_loaded = true
      vim.pack.add { gh 'saecki/crates.nvim' }
      require('crates').setup {}
    end
    local crates = require 'crates'
    local opts = { buffer = event.buf }
    vim.keymap.set('n', '<leader>cu', crates.upgrade_crate, vim.tbl_extend('force', opts, { desc = 'Crates: [U]pgrade crate under cursor' }))
    vim.keymap.set('n', '<leader>ck', crates.show_popup, vim.tbl_extend('force', opts, { desc = 'Crates: Show info popup' }))
  end,
})
