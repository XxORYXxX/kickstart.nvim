-- ============================================================
-- SECTION 17: EDITOR EXTRAS -- zen mode, lazygit, sessions, markdown
-- ============================================================

local gh = require('oryx.util').gh

-- Zen mode and the lazygit floating terminal both ship inside snacks.nvim
-- (already installed in SECTION 4) -- calling them doesn't need a new
-- plugin or a `zen`/`lazygit` entry in that setup table, same as how
-- Snacks.explorer() is already called directly elsewhere in this file.
vim.keymap.set('n', '<leader>tz', function() Snacks.zen() end, { desc = '[T]oggle [Z]en mode' })
-- Needs the `lazygit` binary installed separately (not an nvim plugin).
vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit() end, { desc = '[G]it: lazy[G]it' })

-- ==================== Keymaps added in this pass ====================

-- Close the current buffer WITHOUT breaking the layout: Snacks.bufdelete
-- respects the windows (it replaces the buffer with an empty one instead
-- of closing the window). Plain :bd closes whole windows when there are splits.
vim.keymap.set('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = '[B]uffer [D]elete (keeps the windows)' })

-- GitHub permalink of the line (or visual selection) under the cursor:
-- opens a menu to open it in the browser or copy it to the clipboard.
-- Zero new plugins: it is another snacks module already present.
vim.keymap.set({ 'n', 'v' }, '<leader>gy', function() Snacks.gitbrowse() end, { desc = 'Git: [Y]ank/open GitHub permalink' })

-- Find and replace across the whole project (VSCode-style UI, over ripgrep):
-- match preview, search history, and multi-file replacement. Telescope
-- does not do real replacement -- this gap had been empty forever.
-- Lazy-loads the first time you press it.
-- now also from VISUAL mode: visualSelectionUsage =
-- 'auto-detect' fills the search field with the selection when it is
-- charwise, and limits the SCOPE of the search to the range when it is
-- linewise. In normal mode it behaves exactly as always.
vim.keymap.set({ 'n', 'x' }, '<leader>sR', function()
  vim.pack.add { gh 'MagicDuck/grug-far.nvim' }
  require('grug-far').open { visualSelectionUsage = 'auto-detect' }
end, { desc = '[S]earch & [R]eplace in the project (visual: prefill)' })

-- [[ Floating terminal ]]
-- Snacks.terminal() already ships good defaults out of the box: double
-- <Esc> to drop to normal mode (same idea as the <Esc><Esc> mapping in
-- Section 2, but scoped to this floating window specifically), `q` to
-- hide it, and `gf` to open the file under the cursor -- handy for
-- jumping straight from a stack trace or `ls` listing into the file.
-- Explicit `position = 'float'`: without this it defaults to a BOTTOM
-- SPLIT, not an actual floating window -- confirmed by checking
-- nvim_win_get_config() on it (relative was "", split was "below").
vim.keymap.set(
  { 'n', 't' },
  '<leader>tt',
  function() Snacks.terminal(nil, { win = { position = 'float', width = 0.85, height = 0.85 } }) end,
  { desc = '[T]oggle [T]erminal' }
)

-- Fullscreen toggle for that same floating terminal. Resizes the window
-- in place instead of closing/reopening (which would lose scrollback) --
-- saves whatever float config it had, blows it up to the full screen,
-- and restores the saved one on the next press. Only works while a
-- terminal buffer is focused (silently no-ops otherwise).
do
  local term_saved_win_config = nil
  vim.keymap.set({ 'n', 't' }, '<leader>tF', function()
    local win = vim.api.nvim_get_current_win()
    if vim.bo[vim.api.nvim_win_get_buf(win)].buftype ~= 'terminal' then return end
    if term_saved_win_config then
      vim.api.nvim_win_set_config(win, term_saved_win_config)
      term_saved_win_config = nil
    else
      term_saved_win_config = vim.api.nvim_win_get_config(win)
      vim.api.nvim_win_set_config(win, {
        relative = 'editor',
        width = vim.o.columns,
        height = vim.o.lines - vim.o.cmdheight - 2, -- room for statusline/cmdline
        row = 0,
        col = 0,
      })
    end
  end, { desc = '[T]erminal [F]ullscreen toggle' })
end

-- [[ Session persistence ]]
-- Auto-saves buffer/window layout per project directory, so switching
-- between the robot, Minecraft mods, CheatHub, NeoPlastic, dotfiles, etc.
-- doesn't mean re-opening every file by hand each time.
vim.pack.add { gh 'folke/persistence.nvim' }
require('persistence').setup {}
-- NOT <leader>q -- that's already a standalone keymap (diagnostic
-- quickfix list, Section 2), so it can't also be a prefix.
vim.keymap.set('n', '<leader>Ss', function() require('persistence').load() end, { desc = '[S]ession: restore for this dir' })
vim.keymap.set('n', '<leader>Sl', function() require('persistence').load { last = true } end, { desc = '[S]ession: restore [L]ast (any dir)' })
vim.keymap.set('n', '<leader>Sd', function() require('persistence').stop() end, { desc = "[S]ession: [D]on't save on exit" })

-- [[ Markdown rendering ]]
-- Renders headers/bold/code blocks/tables directly in the buffer instead
-- of raw `#`/`**`/backtick syntax -- useful for the long specs you write
-- (like the robot's Rev 3.0 doc). Treesitter's markdown/markdown_inline
-- parsers are already installed (SECTION 12), which this depends on.
-- Lazy: loads the first time you open a markdown file.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  once = true,
  desc = 'Load render-markdown.nvim',
  callback = function()
    vim.pack.add { gh 'MeanderingProgrammer/render-markdown.nvim' }
    require('render-markdown').setup {}
  end,
})
vim.keymap.set('n', '<leader>tm', '<cmd>RenderMarkdown toggle<cr>', { desc = '[T]oggle [M]arkdown rendering' })

-- Spell-check only in prose (English: markdown, LaTeX, commit
-- messages). z= suggests, ]s/[s jump to errors, zg adds to the
-- dictionary. Remove this autocmd if it gets in the way.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('spell-prose', { clear = true }),
  pattern = { 'markdown', 'tex', 'gitcommit' },
  callback = function() vim.cmd 'setlocal spell spelllang=en' end,
})
