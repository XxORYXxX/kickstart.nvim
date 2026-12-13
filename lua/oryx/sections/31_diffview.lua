-- ============================================================
-- SECTION 31: GIT EXTRA -- diffview.nvim
-- lazygit (<leader>gg) is unbeatable for stage/commit/branch at scale.
-- diffview covers what that flow does NOT do well from Neovim: the
-- diff VIEW -- comparing branch against branch with IDE-style file
-- navigation, and the history of ONE file (who touched this line and
-- in which commit, with the per-commit diff). Lazy-loads on first use:
-- until you press <leader>gd nothing is downloaded or configured.
--
--   <leader>gd  -- DiffviewOpen: change view (no arguments = against
--                  HEAD; accepts args like git-diff: <leader>gd followed
--                  by :DiffviewOpen main...staging in the prompt).
--   <leader>gh  -- history of the CURRENT file (default branch).
--   <leader>gq  -- close the view (restores your exact previous layout).
-- ============================================================

local gh = require('oryx.util').gh

local diffview_loaded = false
local function ensure_diffview()
  if diffview_loaded then return end
  diffview_loaded = true
  -- Deps: none hard (uses mini.icons for icons, already present with
  -- its nvim-web-devicons mock -- Section 4).
  vim.pack.add { gh 'sindrets/diffview.nvim' }
  require('diffview').setup {
    view = {
      -- The merge_tool is the other gem: with merge conflicts,
      -- :DiffviewOpen shows a 4-pane editor per conflict -- but only
      -- if you open it on purpose, not by default. (left as default)
      merge_tool = { layout = 'diff3_mixed' },
    },
    -- quick guide inside the view: <tab> jumps file to file,
    -- xc/Xc stages/restores the file under the cursor, zo/zc folds
    -- contexts. :h diffview for the rest.
  }
end

vim.keymap.set('n', '<leader>gd', function()
  ensure_diffview()
  vim.cmd 'DiffviewOpen'
end, { desc = '[G]it: [D]iffview (changes / branches)' })

vim.keymap.set('n', '<leader>gh', function()
  ensure_diffview()
  vim.cmd 'DiffviewFileHistory %'
end, { desc = '[G]it: current file [H]istory' })

vim.keymap.set('n', '<leader>gq', function()
  if diffview_loaded then vim.cmd 'DiffviewClose' end
end, { desc = '[G]it: [Q]uit diffview (restores layout)' })
