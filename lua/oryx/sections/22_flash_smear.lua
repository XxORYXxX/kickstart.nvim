-- ============================================================
-- SECTION 22: VISUAL WOW -- flash.nvim (jump anywhere) + smear-cursor.nvim
-- ============================================================

local gh = require('oryx.util').gh

-- [[ flash.nvim: type 2-3 chars, press the label, land anywhere on screen ]]
-- Also works across split windows, and `S` jumps by Treesitter node
-- (function/param/block) instead of by character. This is genuinely the
-- "how did you just do that" one, not just decoration.
-- NOTE: this takes over bare `s` (native Vim: substitute-char) and `S`
-- (substitute-line) in normal/visual/operator-pending mode -- `cl` or
-- `xi` still do what `s` used to. This is the standard, expected
-- trade-off everyone who adopts flash.nvim makes; nothing else in this
-- config was using those keys.
vim.pack.add { gh 'folke/flash.nvim' }
require('flash').setup {}
vim.keymap.set({ 'n', 'x', 'o' }, 's', function() require('flash').jump() end, { desc = 'Flash' })
vim.keymap.set({ 'n', 'x', 'o' }, 'S', function() require('flash').treesitter() end, { desc = 'Flash Treesitter' })
vim.keymap.set('o', 'r', function() require('flash').remote() end, { desc = 'Remote Flash' })
vim.keymap.set({ 'x', 'o' }, 'R', function() require('flash').treesitter_search() end, { desc = 'Treesitter Search' })
vim.keymap.set('c', '<C-s>', function() require('flash').toggle() end, { desc = 'Toggle Flash Search' })

-- [[ smear-cursor.nvim: animated liquid cursor trail ]]
-- Purely cosmetic, purely "wow" -- this is the one that makes people ask
-- "wait, how is your cursor doing that in a terminal." Conflicts with
-- mini.animate's OWN cursor animation if both run (confirmed via
-- LazyVim's own smear-cursor module, which explicitly disables
-- mini.animate's cursor sub-module for this exact reason) -- so that one
-- gets turned off here; scroll/resize/open-close animations from
-- mini.animate are untouched.
vim.pack.add { gh 'sphamba/smear-cursor.nvim' }
require('smear_cursor').setup {
  -- If your terminal font has "legacy computing symbols" (Cascadia Code
  -- and a few others do), set this true for a much less blocky smear.
  -- Turned on per your request. Honest caveat: "Nerd Fonts Mono" alone
  -- doesn't guarantee this -- Nerd Fonts' patcher adds icon sets
  -- (Powerline, Font Awesome, Devicons, etc), not the Unicode "Legacy
  -- Computing" block (U+1FB00+) these sextant glyphs come from. Whether
  -- they render smoothly depends on whatever BASE font got patched --
  -- Cascadia Code is the one with confirmed native support; other bases
  -- may or may not have it. Quick way to check for yourself: run
  -- `echo "🬀🬁🬂🬃🬄🬅🭎🭐"` in your terminal (works in Nushell too, no escape
  -- sequences needed) -- if you see clean partial-block glyphs, you're
  -- good; if you see empty boxes or tofu, flip this back to false.
  legacy_computing_symbols_support = true,
}
-- mini.animate's cursor sub-module was already disabled for this reason
-- back in Section 4, right where mini.animate itself is set up.
