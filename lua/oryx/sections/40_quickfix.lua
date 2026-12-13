-- ============================================================
-- SECTION 40: QUICKER.NVIM + TODO jumps -- the two workhorses of the quickfix
-- Your quickfix gets EVERYTHING: :grep (Section 1), :MznRun (Section 6B),
-- checkstyle/pmd, golangci-lint, markdownlint (Section 18), :TodoQuickFix
-- (below)... and the native one is a flat file:line list with no
-- highlighting and no editing. quicker turns it into something worthy:
-- syntax-highlighted preview, expandable context per entry, and list editing.
--
--   > (in qf)   expands 2 lines of context around each entry
--   < (in qf)   collapses the context
--   (also:      edit the qf list as a buffer and save = reorder
--               entries; see :h quicker)
--
-- And the TODOs: todo-comments (Section 4) highlighted them but did not
-- let you JUMP between them or list them. Now:
--
--   ]t / [t       next/previous TODO/FIXME/WARNING/HACK comment
--   <leader>st    all the project's TODOs in telescope
--   <leader>sT    same in Trouble (grouped by type)
--   :TodoQuickFix / :TodoLocList -- to whichever list you prefer
--
-- NOTE: ]t/[t override Neovim 0.11's builtin "next/previous TAB"
-- (Section 30's note announced it as "you don't use tabs"). The trade
-- is confirmed: jumping TODOs daily > jumping tabs you never use.
-- ============================================================

local gh = require('oryx.util').gh

-- [[ quicker.nvim: lazy on the first quickfix that opens ]]
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  once = true,
  desc = 'Load quicker.nvim',
  callback = function()
    vim.pack.add { gh 'stevearc/quicker.nvim' }
    -- It comes well equipped by default: treesitter+LSP highlighting
    -- of each line, headers separating by file, list editing as a
    -- normal buffer, and sane opts (no relative numbers, no wrap).
    -- Only the two context keys are added.
    require('quicker').setup {
      keys = {
        {
          '>',
          function() require('quicker').expand { before = 2, after = 2, add_to_existing = true } end,
          desc = 'quicker: expand context',
        },
        {
          '<',
          function() require('quicker').collapse() end,
          desc = 'quicker: collapse context',
        },
      },
    }
  end,
})

-- [[ TODO jumps and lists (todo-comments already loaded in Section 4) ]]
vim.keymap.set('n', ']t', function() require('todo-comments').jump_next() end, { desc = 'Next TODO (TODO/FIXME/HACK/WARNING)' })

vim.keymap.set('n', '[t', function() require('todo-comments').jump_prev() end, { desc = 'Previous TODO' })

vim.keymap.set('n', '<leader>st', '<cmd>TodoTelescope<cr>', { desc = '[S]earch project [T]ODOs' })

vim.keymap.set('n', '<leader>sT', '<cmd>TodoTrouble<cr>', { desc = '[S]earch TODOs in Trouble (by type)' })

-- Useful variants without a keymap: :TodoTelescope keywords=TODO,FIX
-- filters by exact word; :TodoQuickFix sends them to the qf list
-- (which just now looks good with quicker).
