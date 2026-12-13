-- ============================================================
-- SECTION 26: REST CLIENT -- kulala.nvim
-- rest.nvim (the older, more commonly-referenced option) is archived by
-- its own maintainer as of this year -- kulala.nvim is the actively
-- maintained replacement it points people to, not just my own preference.
-- Write requests in a plain .http file, run them, see the response
-- without leaving Neovim -- same idea as Bruno/Insomnium, which you
-- already have as GUI apps.
-- ============================================================

local gh = require('oryx.util').gh

-- .http isn't a filetype Neovim recognizes by default.
vim.filetype.add { extension = { http = 'http' } }
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'http', 'rest' },
  once = true,
  desc = 'Load kulala.nvim',
  callback = function()
    vim.pack.add { gh 'mistweaverco/kulala.nvim' }
    require('kulala').setup {}
    local opts = { buffer = true }
    vim.keymap.set('n', '<leader>Rs', function() require('kulala').run() end, vim.tbl_extend('force', opts, { desc = '[R]EST: [S]end request' }))
    vim.keymap.set('n', '<leader>Ra', function() require('kulala').run_all() end, vim.tbl_extend('force', opts, { desc = '[R]EST: send [A]ll in file' }))
    vim.keymap.set('n', '<leader>Rb', function() require('kulala').scratchpad() end, vim.tbl_extend('force', opts, { desc = '[R]EST: scratchpad' }))
  end,
})
