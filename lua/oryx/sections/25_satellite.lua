-- ============================================================
-- SECTION 25: SCROLLBAR -- satellite.nvim
-- Decorated scrollbar on the right edge: diagnostics, git hunks, search
-- matches, and marks all show up as marks on it, so you can see where the
-- errors/changes/matches are in the WHOLE file without scrolling there.
-- gitsigns handler needs gitsigns.nvim, already installed (Section 4).
-- ============================================================

local gh = require('oryx.util').gh

vim.pack.add { gh 'lewis6991/satellite.nvim' }
require('satellite').setup {
  handlers = {
    search = { enable = true },
    diagnostic = { enable = true },
    gitsigns = { enable = true },
    marks = { enable = true },
  },
}
