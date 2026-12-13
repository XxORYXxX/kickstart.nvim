-- ============================================================
-- SECTION 39: YANKY.NVIM -- paste history (yank ring)
-- Vim's oldest problem: you pasted the wrong line because you copied
-- something else 10 seconds ago. Yanky keeps the last 100 yanked things
-- (persisted in shada, they survive restarts) and lets you cycle the
-- content of the LAST paste without pasting over it again:
--
--   p / P        normal paste (after p, what follows applies)
--   <C-n>        "no, I meant the next one in the history" -- replaces
--   <C-p>        ... the previous one in the history
--   gp / gP      paste and leave the cursor AFTER the text
--   <leader>sp   telescope picker with a preview of the whole history
--
-- `y` is NOT remapped: the highlight-on-yank autocmd of Section 2
-- and yanky observe the same events (TextYankPost) and the native one
-- already registers into the ring just with the p/P here.
-- ============================================================

local gh = require('oryx.util').gh

vim.pack.add { gh 'gbprod/yanky.nvim' }
require('yanky').setup {
  -- defaults: 100 entries, storage = shada (zero dependencies),
  -- syncs with the numbered registers "1-"9 (which keep existing as
  -- always for "2p etc).
  ring = { history_length = 100, storage = 'shada' },
  -- sync_with_ring is OFF. It registers FocusGained/
  -- FocusLost autocmds that read the + register SYNCHRONOUSLY --
  -- 500 ms after you leave the window and again when you return --
  -- so a hung wl-paste/xclip froze the editor on EVERY alt-tab
  -- ("nvim stops responding when I go to another window"). With it
  -- off, focus switches never touch the clipboard; the ring still
  -- records everything you yank inside Neovim. Re-enable (safe now:
  -- Section 1 bounds every provider read with `timeout 2`) if you
  -- want external copies to join the ring again.
  system_clipboard = { sync_with_ring = false },
}

vim.keymap.set({ 'n', 'x' }, 'p', '<Plug>(YankyPutAfter)', { desc = 'Paste after (yanky: <C-n>/<C-p> cycle)' })
vim.keymap.set({ 'n', 'x' }, 'P', '<Plug>(YankyPutBefore)', { desc = 'Paste before (yanky)' })
vim.keymap.set({ 'n', 'x' }, 'gp', '<Plug>(YankyGPutAfter)', { desc = 'Paste after with cursor at the end' })
vim.keymap.set({ 'n', 'x' }, 'gP', '<Plug>(YankyGPutBefore)', { desc = 'Paste before with cursor at the end' })

-- The cycle: ONLY after a p/P, and only in normal mode (blink uses
-- these same <C-n>/<C-p> INSIDE the completion menu -- different modes,
-- they never see each other).
vim.keymap.set('n', '<C-n>', '<Plug>(YankyNextEntry)', { desc = 'Yanky: next history entry' })
vim.keymap.set('n', '<C-p>', '<Plug>(YankyPreviousEntry)', { desc = 'Yanky: previous history entry' })

-- Telescope picker with a preview of each entry's content (with the
-- frozen charwise/linewise/blockwise selection -- it pastes the same
-- way it was yanked).
pcall(require('telescope').load_extension, 'yank_history')
vim.keymap.set('n', '<leader>sp', function() require('telescope').extensions.yank_history.yank_history() end, { desc = '[S]earch [P]aste history (yanky)' })
