-- ============================================================
-- SECTION 24: PURE FUN -- cellular-automaton.nvim
-- No practical purpose whatsoever, which is the entire point. Turns the
-- current buffer's content into a cellular-automaton animation (rain,
-- Conway's Game of Life). 2k+ stars, well-known in the community for
-- exactly this reason. Ctrl-c stops it if you get bored mid-animation.
-- ============================================================

local gh = require('oryx.util').gh

vim.pack.add { gh 'Eandrju/cellular-automaton.nvim' }
-- NOT <leader>f -- that's already a standalone keymap (Format buffer,
-- Section 10), so it can't also be a prefix (same class of bug as the
-- <leader>q mixup earlier in this conversation).
vim.keymap.set('n', '<leader>Fl', '<cmd>CellularAutomaton make_it_rain<cr>', { desc = '[F]un: make it rain' })
vim.keymap.set('n', '<leader>Fg', '<cmd>CellularAutomaton game_of_life<cr>', { desc = '[F]un: game of life' })
