-- ============================================================
-- SECTION 11: AUTOCOMPLETE & SNIPPETS
-- blink.cmp and luasnip setup
-- ============================================================

local gh = require('oryx.util').gh

-- [[ Snippet Engine ]]

-- NOTE: You can also specify plugin using a version range for its git tag.
--  See `:help vim.version.range()` for more info
vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
require('luasnip').setup {}

-- `friendly-snippets`: premade snippets for most languages/frameworks.
--    https://github.com/rafamadriz/friendly-snippets
vim.pack.add { gh 'rafamadriz/friendly-snippets' }
require('luasnip.loaders.from_vscode').lazy_load()

-- [[ Autocomplete Engine ]]
vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
require('blink.cmp').setup {
  keymap = {
    -- BUG FIX: this was `preset = 'default'`, which is why Tab/Enter
    -- didn't insert the suggestion. Under 'default', Tab ONLY moves
    -- between snippet tab-stops (never accepts), and Enter isn't bound
    -- to accept at all -- the actual accept key in that preset is <C-y>,
    -- which is easy to miss coming from an editor where Tab/Enter just
    -- work. 'super-tab' makes Tab accept/cycle suggestions (falls back
    -- to snippet-jump if a snippet is active, and to a normal Tab
    -- keystroke if there's nothing to accept), and the explicit <CR>
    -- entry below adds Enter-to-accept on top of that -- 'fallback' on
    -- both means a normal Tab or newline still happens when no menu is
    -- open, so normal typing isn't affected.
    preset = 'super-tab',
    ['<CR>'] = { 'accept', 'fallback' },

    -- All presets have the following mappings:
    -- <c-space>: Open menu or open docs if already open
    -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
    -- <c-e>: Hide menu
    -- <c-k>: Toggle signature help
    --
    -- See `:help blink-cmp-config-keymap` for defining your own keymap

    -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
    --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
  },

  appearance = {
    -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
    -- Adjusts spacing to ensure icons are aligned
    nerd_font_variant = 'mono',
  },

  completion = {
    -- By default, you may press `<c-space>` to show the documentation.
    -- Optionally, set `auto_show = true` to show the documentation after a delay.
    documentation = { auto_show = false, auto_show_delay_ms = 500 },
  },

  sources = {
    -- 'buffer' added: in the languages WITHOUT an LSP in your list
    -- (Prolog, BQN, ASP, MiniZinc, Q#) it is the only completion source
    -- that exists; and in those with an LSP it barely gets in the way
    -- because it carries a negative score (it never beats a server
    default = { 'lsp', 'path', 'snippets', 'buffer' },
    providers = {
      buffer = { score_offset = -3 },
    },
  },

  snippets = { preset = 'luasnip' },

  -- Rust fuzzy matcher: faster and typo-tolerant. blink downloads the
  -- prebuilt binary for the pinned release tag (1.*) on first use and
  -- silently falls back to the Lua matcher if that is not possible.
  -- See `:help blink-cmp-config-fuzzy`.
  fuzzy = { implementation = 'prefer_rust' },

  -- Shows a signature help window while you type arguments for a function
  signature = { enabled = true },
}
