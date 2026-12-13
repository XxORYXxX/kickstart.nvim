-- ============================================================
-- SECTION 41: LIGHTBULB (visible code actions) + TS-AUTOTAG
-- Two minor gaps that add up:
--   1) gra (code action, Section 6) only "shines" when you ALREADY know
--      there is an action. Lightbulb's bulb TELLS you: a sign in the
--      signcolumn whenever the cursor rests on a line with available
--      actions (fix, refactor, quickfix). With 39 languages and servers
--      of uneven maturity, the passive notice is what makes them get USED.
--      what makes them get USED.
--   2) In html/tsx/vue/svelte/heex, renaming a tag by hand means
--      editing two places (opening and closing). ts-autotag keeps the
--      pair in sync when editing either one, and closes the tag when
--      you type '</'. You notice it every minute with Angular and
--      Phoenix templates.
-- ============================================================

local gh = require('oryx.util').gh

-- [[ nvim-lightbulb: new API (autocmd inside setup; no manual
-- autocmd needed anymore, and no :Lightbulb command exists) ]]
vim.pack.add { gh 'kosayoda/nvim-lightbulb' }
require('nvim-lightbulb').setup {
  -- The bulb appears on CursorHold (250ms of stillness, your
  -- updatetime from Section 1 -- same event as the LSP document
  -- highlight, no new work added).
  autocmd = {
    enabled = true,
    events = { 'CursorHold', 'CursorHoldI' },
    pattern = { '*' },
  },
  -- Sign only (left column). The virtual-text and float handlers
  -- exist but would fill the screen next to the virtual diagnostics
  -- you already have (Section 2).
  sign = { enabled = true, text = '󰌵' },
  virtual_text = { enabled = false },
  -- ignore noisy servers if they ever get in the way:
  -- ignore = { ft = { 'oil' } },
}

-- [[ nvim-ts-autotag: new API (opts table; it is NO LONGER an
-- nvim-treesitter module -- it works with Section 12's main branch ]]
vim.pack.add { gh 'windwp/nvim-ts-autotag' }
require('nvim-ts-autotag').setup {
  opts = {
    enable_close = true, -- closes <div> when you type '</'
    enable_rename = true, -- renames the pair when either one is edited
    enable_close_on_slash = false, -- on typing '<div/' -- off: it clashes
    -- with the habit of autocompleting via blink first
  },
}
