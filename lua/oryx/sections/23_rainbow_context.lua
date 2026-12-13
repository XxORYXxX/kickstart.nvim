-- ============================================================
-- SECTION 23: MORE VISUAL WOW -- rainbow-delimiters + sticky context
-- ============================================================

local gh = require('oryx.util').gh

-- [[ rainbow-delimiters.nvim: matching brackets colored by nesting depth ]]
-- Not the old nvim-ts-rainbow/nvim-ts-rainbow2 -- both are deprecated
-- (they were nvim-treesitter modules, and nvim-treesitter dropped its
-- module system, which is also exactly why this config uses the `main`
-- branch API -- `require('nvim-treesitter').install()` -- instead of the
-- old `require('nvim-treesitter.configs').setup{}` pattern elsewhere in
-- this file). This is the actively maintained standalone successor.
-- No setup() call needed -- it reads from vim.g.rainbow_delimiters. Your
-- Dracula colorscheme already themes all 7 RainbowDelimiter* highlight
-- groups with real palette colors (checked its source directly), so this
-- looks right out of the box, no extra styling needed here.
vim.pack.add { gh 'HiPhish/rainbow-delimiters.nvim' }
vim.g.rainbow_delimiters = {
  strategy = {
    [''] = 'rainbow-delimiters.strategy.global',
    vim = 'rainbow-delimiters.strategy.local',
  },
  query = {
    [''] = 'rainbow-delimiters',
    lua = 'rainbow-blocks',
  },
  highlight = {
    'RainbowDelimiterRed',
    'RainbowDelimiterYellow',
    'RainbowDelimiterBlue',
    'RainbowDelimiterOrange',
    'RainbowDelimiterGreen',
    'RainbowDelimiterViolet',
    'RainbowDelimiterCyan',
  },
}

-- [[ nvim-treesitter-context: sticky function/class header while scrolling ]]
-- Scroll deep into a long function and the `if`/`for`/`function` line
-- that opened the block you're in stays pinned at the top instead of
-- scrolling out of view -- you never lose track of which function/class
-- you're actually inside. Skipped a separate winbar-breadcrumb plugin
-- (nvim-navic and similar) on purpose: same "where am I" purpose as
-- this, and running both would just be visual clutter for no extra
-- information.
vim.pack.add { gh 'nvim-treesitter/nvim-treesitter-context' }
require('treesitter-context').setup {
  max_lines = 3, -- cap how much vertical space this can eat even in deeply-nested code
}
