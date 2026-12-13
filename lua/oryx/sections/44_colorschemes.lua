-- ============================================================
-- SECTION 44: COLORSCHEMES ALTERNATIVOS -- tokyonight, catppuccin, kanagawa
-- Dracula remains the default theme (Section 4); these three are the
-- quality "change of clothes" for <leader>uC, which already does a live
-- preview while you move through the list (Section 30). Zero setup()
-- -- with no configuration they use their defaults, which are exactly
-- the ones everybody uses; and zero startup cost: an unloaded colorscheme
-- is just one more file on disk until :colorscheme asks for it.
--
--   tokyonight     folke's "deep blue" -- the default variant;
--                  -storm/-moon/-day/-night via <leader>uC
--   catppuccin     soft pastel; -mocha/-macchiato/-frappe/-latte
--   kanagawa       Japanese "sumi-e"; -wave/-dragon
--
-- To make one of these the real DEFAULT: change the
-- vim.cmd.colorscheme 'dracula' line of Section 4 (and lualine's theme
-- 'dracula-nvim' for the corresponding one -- lualine ships all three
-- preparados: 'tokyonight', 'catppuccin', 'kanagawa').
-- (termguicolors is on by default since Neovim 0.10 -- nothing to touch.)
-- nothing to touch.)
-- ============================================================

local gh = require('oryx.util').gh

vim.pack.add {
  gh 'folke/tokyonight.nvim',
  gh 'catppuccin/nvim',
  gh 'rebelot/kanagawa.nvim',
}
