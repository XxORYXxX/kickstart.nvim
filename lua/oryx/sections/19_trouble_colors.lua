-- ============================================================
-- SECTION 19: UNIVERSAL POLISH -- Trouble.nvim + inline color preview
-- Trouble is the one addition here that upgrades every language equally,
-- independent of how developed that language's own LSP/DAP/test story is --
-- it's a nicer UI over vim.diagnostic, which every LSP already feeds
-- regardless of maturity.
-- ============================================================

local gh = require('oryx.util').gh

vim.pack.add { gh 'folke/trouble.nvim' }
require('trouble').setup {}
vim.keymap.set('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', { desc = 'Trouble: Diagnostics (workspace)' })
vim.keymap.set('n', '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', { desc = 'Trouble: Diagnostics (buffer)' })
vim.keymap.set('n', '<leader>xs', '<cmd>Trouble symbols toggle focus=false<cr>', { desc = 'Trouble: Symbols outline' })
vim.keymap.set('n', '<leader>xl', '<cmd>Trouble lsp toggle focus=false win.position=right<cr>', { desc = 'Trouble: LSP refs/defs' })
vim.keymap.set('n', '<leader>xq', '<cmd>Trouble qflist toggle<cr>', { desc = 'Trouble: Quickfix list' })

-- Inline color swatches for hex/rgb/css-named colors AND Tailwind classes
-- (bg-red-500, etc) -- relevant given how much Tailwind you write.
vim.pack.add { gh 'brenoprata10/nvim-highlight-colors' }
require('nvim-highlight-colors').setup { enable_tailwind = true }
