-- ============================================================
-- SECTION 37: OIL.NVIM -- the filesystem AS a buffer
-- Section 17 left exactly this pending, and here it is: the snacks
-- explorer (<leader>e) is for LOOKING; oil is for EDITING. A directory
-- opens as a normal buffer where renaming is editing the name, creating
-- a file is adding a line, deleting is dd -- and :w applies EVERYTHING
-- at once (with a confirmation of the changes shown above).
-- Vim-vinegar on steroids, from conform.nvim's author.
--
--   -            opens the parent directory of the current file (vinegar)
--   :Oil       opens any directory
--   :Oil --float    floating version
--   :w         applies the changes (rename/move/create/delete)
--   <CR>       enters the file/directory under the cursor
--
-- '-' overrides the builtin "go up one line" (k already does that).
-- 'nvim .' now opens oil instead of an empty netrw: setup() takes over
-- directory buffers. To go back to netrw: comment out the setup.
-- ============================================================

local gh = require('oryx.util').gh

-- No dependencies (it uses its own render; icons come from
-- mini.icons with its devicons mock, Section 4).
vim.pack.add { gh 'stevearc/oil.nvim' }
require('oil').setup {
  -- view_options already hides what .gitignore ignores by default;
  -- see the hidden with `g?` (oil's in-buffer help, everything comes
  -- with a toggle) or by setting show_hidden = true.
  view_options = {
    show_hidden = false,
  },
  -- Confirmation window on :w with the detected moves: by default it
  -- asks only when something is ambiguous (a rename detected as
  -- delete+create). This is the part that avoids disasters.
  skip_confirm_for_simple_edits = false,
}

vim.keymap.set('n', '-', '<cmd>Oil<cr>', { desc = 'oil: open parent directory' })

-- Deliberate coexistence with the snacks explorer: <leader>e (Section
-- 5) remains the tree for orientation; '-' is the quick editor for
-- names/paths. Two different tools, zero conflict.
