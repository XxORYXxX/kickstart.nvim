-- ============================================================
-- SECTION 30: UI/UX -- <leader>u toggles, <leader>w windows,
-- path yank <leader>y, extra Telescope pickers and visual indenting
--
-- New groups documented in which-key (Section 4, edited in this
-- round). Everything here is pure keymaps -- zero new plugins, zero
-- startup cost: the UI is already loaded.
-- ============================================================

-- ============ <leader>u: interface toggles ============
-- The <leader>t group already has the "editor" toggles (zen, markdown,
-- inlay hints, relativenumber, blame). <leader>u groups the "how the
-- information looks" ones so that t and u do not become a junk drawer.

-- Wrap: wrap long lines in THIS window (it is window-local, i.e.
-- (you can have it only in the notes file, not in code).
-- linebreak wraps by words instead of by characters (typographic
-- wrap) -- it activates only together with wrap so the behavior of
-- unwrapped text does not change.
vim.keymap.set('n', '<leader>uw', function()
  vim.wo.wrap = not vim.wo.wrap
  vim.wo.linebreak = vim.wo.wrap
  vim.notify('wrap: ' .. (vim.wo.wrap and 'ON' or 'OFF'))
end, { desc = '[U]i: toggle [W]rap for this window' })

-- Spell-check on demand in ANY buffer (not just prose, where the
-- 'spell-prose' autocmd of Section 17 already turns it on). Pure toggle.
vim.keymap.set('n', '<leader>us', function()
  vim.opt_local.spelllang = 'en'
  vim.cmd 'setlocal spell!'
  vim.notify('spell: ' .. (vim.wo.spell and 'ON' or 'OFF'))
end, { desc = '[U]i: toggle [S]pell in this buffer' })

-- Virtual diagnostics: the end-of-line text. When a noisy LSP
-- (jdtls with a half-built project, sonarlint) saturates, this turns
-- off ONLY the floating text -- underline, signcolumn, Trouble and ]d
-- stay the same. vim.diagnostic.config() without arguments returns the
-- current config, so the toggle reads the real state, not a mirror.
vim.keymap.set('n', '<leader>ud', function()
  local vt = vim.diagnostic.config().virtual_text
  vim.diagnostic.config { virtual_text = not vt }
  vim.notify('virtual_text: ' .. (vt and 'OFF' or 'ON'))
end, { desc = '[U]i: toggle [D]iagnostics text (virtual_text)' })

-- Format on save: global switch honored by format_on_save (Section 10,
-- edited in this round to read vim.g.disable_autoformat). Typical
-- use: turn it off while you rearrange a large file in blocks.
vim.keymap.set('n', '<leader>uf', function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify('format-on-save: ' .. (vim.g.disable_autoformat and 'OFF' or 'ON'))
end, { desc = '[U]i: toggle [F]ormat-on-save' })

-- Change colorscheme with LIVE preview (telescope applies the theme
-- as you move through the list; <Esc> restores the one you had).
vim.keymap.set(
  'n',
  '<leader>uC',
  function() require('telescope.builtin').colorscheme { enable_preview = true } end,
  { desc = '[U]i: pick a [C]olorscheme (live preview)' }
)

-- ============ <leader>w: window management ============
-- C-w is already the native prefix (and <C-hjkl> navigates, Section 2);
-- this group exists for the CREATE/destroy operations that in C-w take
-- two more keys (C-w s / C-w v / C-w o / C-w =) and have no mnemonic
-- worth memorizing. wv = vertical, wh = horizontal (native H for a vertical
-- split is horizontAL -- here v/h say WHERE the dividing line falls).
vim.keymap.set('n', '<leader>wv', '<C-w>v', { desc = '[W]indow: split [V]ertical' })
vim.keymap.set('n', '<leader>wh', '<C-w>s', { desc = '[W]indow: split [H]orizontal' })
vim.keymap.set('n', '<leader>wc', '<C-w>c', { desc = '[W]indow: [C]lose current window' })
vim.keymap.set('n', '<leader>wo', '<C-w>o', { desc = '[W]indow: close the [O]thers (only this one)' })
vim.keymap.set('n', '<leader>w=', '<C-w>=', { desc = '[W]indow: equalize sizes' })
-- Resize with natural repetition: 3<leader>w+ widens by 9 lines.
vim.keymap.set('n', '<leader>w+', '<cmd>resize +3<cr>', { desc = '[W]indow: +3 rows' })
vim.keymap.set('n', '<leader>w-', '<cmd>resize -3<cr>', { desc = '[W]indow: -3 rows' })
vim.keymap.set('n', '<leader>w>', '<cmd>vertical resize +5<cr>', { desc = '[W]indow: +5 columns' })
vim.keymap.set('n', '<leader>w<', '<cmd>vertical resize -5<cr>', { desc = '[W]indow: -5 columns' })

-- ============ <leader>y: yank paths of the current file ============
-- To the clipboard (which already syncs with the OS, Section 1). The
-- three formats you actually need when writing issues, docs or CI.
vim.keymap.set('n', '<leader>yp', function()
  local path = vim.fn.expand '%:~:.'
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path)
end, { desc = '[Y]ank: relative [P]ath' })
vim.keymap.set('n', '<leader>yf', function()
  local path = vim.fn.expand '%:p'
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path)
end, { desc = '[Y]ank: [F]ull absolute path' })
vim.keymap.set('n', '<leader>yn', function()
  local name = vim.fn.expand '%:t'
  vim.fn.setreg('+', name)
  vim.notify('Copied: ' .. name)
end, { desc = '[Y]ank: file [N]ame only' })

-- ============ Telescope pickers that were missing ============
-- Jumplist: YOUR jump history (Ctrl-o/Ctrl-i move backwards/forwards
-- through it; this picker shows it all to jump directly).
vim.keymap.set('n', '<leader>sj', function() require('telescope.builtin').jumplist() end, { desc = '[S]earch: [J]umplist (jump history)' })
-- Marks: the m/M/a-z marks of the buffer and file, with preview.
vim.keymap.set('n', '<leader>sm', function() require('telescope.builtin').marks() end, { desc = '[S]earch: buffer/file [M]arks' })

-- ============ Visual indenting that keeps the selection ============
-- Native < / > behavior in visual mode de-selects after indenting;
-- <gv / >gv re-select, so pressing repeatedly indents in a cascade
-- without redoing V. Among the oldest Vim QoL tricks that still cost
-- people time to find in 2026.
vim.keymap.set('v', '<', '<gv', { desc = 'Indent left (keeps the selection)' })
vim.keymap.set('v', '>', '>gv', { desc = 'Indent right (keeps the selection)' })

-- Reference note -- bracket-list navigation (builtin since Neovim
-- 0.11, no vim-unimpaired needed, nothing to define):
--   ]q / [q   next/previous quickfix entry          ( grep results,
--   ]l / [l   same for the location-list                :MznRun, checkstyle)
--   ]b / [b   next/previous buffer
--   ]t / [t   next/previous tab (you don't use tabs, but it exists)
--   ]d / [d   next/previous diagnostic (with automatic float via
--             the jump.on_jump of Section 2)
--   ]h / [h   git hunks -- these ARE from gitsigns (Section 4)
-- ]d/[d and ]q/[q are the ones you will use most, with 39 languages
-- each throwing different diagnostics.
