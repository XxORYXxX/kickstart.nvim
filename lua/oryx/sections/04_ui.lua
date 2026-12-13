-- ============================================================
-- SECTION 4: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================

local gh = require('oryx.util').gh
local startup_ms = require('oryx.util').startup_ms

-- [[ Installing and Configuring Plugins ]]
--
-- To install a plugin simply call `vim.pack.add` with its git url.
-- This will download the default branch of the plugin, which will usually be `main` or `master`
-- You can also have more advanced specs, which we will talk about later.
--
-- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.
--
-- For example, lets say we want to install `guess-indent.nvim` - a plugin for
-- automatically detecting and setting the indentation.
--
-- We first install it from https://github.com/NMAC427/guess-indent.nvim
-- and then call its `setup()` function to start it with default settings.
vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
require('guess-indent').setup {}

-- Here is a more advanced configuration example that passes options to `gitsigns.nvim`
--
-- See `:help gitsigns` to understand what each configuration key does.
-- Adds git related signs to the gutter, as well as utilities for managing changes
vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
require('gitsigns').setup {
  signs = {
    add = { text = '+' }, ---@diagnostic disable-line: missing-fields
    change = { text = '~' }, ---@diagnostic disable-line: missing-fields
    delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
    topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
    changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
  },
  -- Keymaps recommended by the gitsigns README itself, via on_attach.
  -- FIX from this pass: the '<leader>h' group had been announced
  -- in which-key all along ("Git [H]unk") but these keymaps were
  -- never actually wired -- the old comment said "Enable gitsigns
  -- recommended keymaps first". Now they are: ]h/[h navigate hunks, h* acts.
  on_attach = function(bufnr)
    local gs = package.loaded.gitsigns
    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end
    -- Hunk navigation (nav_hunk is the modern API; next_hunk/prev_hunk are deprecated)
    map('n', ']h', function() gs.nav_hunk 'next' end, { desc = 'Git: next hunk' })
    map('n', '[h', function() gs.nav_hunk 'prev' end, { desc = 'Git: previous hunk' })
    -- Actions on hunks (':Gitsigns ...' instead of direct functions so
    -- they work the same in visual mode with line counts)
    map({ 'n', 'v' }, '<leader>hs', ':Gitsigns stage_hunk<CR>', { desc = 'Git [H]unk [S]tage' })
    map({ 'n', 'v' }, '<leader>hr', ':Gitsigns reset_hunk<CR>', { desc = 'Git [H]unk [R]eset' })
    map('n', '<leader>hS', gs.stage_buffer, { desc = 'Git: [S]tage whole buffer' })
    map('n', '<leader>hR', gs.reset_buffer, { desc = 'Git: [R]eset whole buffer' })
    map('n', '<leader>hu', gs.undo_stage_hunk, { desc = 'Git: [u]ndo stage hunk' })
    map('n', '<leader>hp', gs.preview_hunk, { desc = 'Git: [p]review hunk' })
    map('n', '<leader>hb', function() gs.blame_line { full = true } end, { desc = 'Git: line [b]lame' })
    map('n', '<leader>hd', gs.diffthis, { desc = 'Git: [d]iff vs index' })
    map('n', '<leader>hD', function() gs.diffthis '~' end, { desc = 'Git: [D]iff vs last commit' })
    -- <leader>tb fits the existing [T]oggle group (tz/th/tm/tr...)
    map('n', '<leader>tb', gs.toggle_current_line_blame, { desc = '[T]oggle virtual line [b]lame' })
    -- 'ih' text object (inside hunk) for vim/visual/operator
    map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', { desc = 'Git: hunk text object' })
  end,
}

-- Useful plugin to show you pending keybinds.
vim.pack.add { gh 'folke/which-key.nvim' }
require('which-key').setup {
  -- Delay between pressing a key and opening which-key (milliseconds)
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  -- Document existing key chains
  spec = {
    { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
    { '<leader>t', group = '[T]oggle' },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- keymaps ALREADY defined in gitsigns' on_attach (Section 4)
    { 'gr', group = 'LSP Actions', mode = { 'n' } },
    { '<leader>j', group = '[J]ava' },
    { '<leader>d', group = '[D]ebug' },
    { '<leader>n', group = '[N]eotest' },
    { '<leader>c', group = '[C]ompetitive programming' },
    { '<leader>g', group = '[G]it (lazygit)' },
    { '<leader>S', group = '[S]ession' },
    { '<leader>b', group = '[B]uffer' }, -- <leader>bd (close buffer) lives in Section 17
    { '<leader>w', group = '[W]indow (splits and size)' }, -- Section 30
    { '<leader>u', group = '[U]i: how info is displayed' }, -- Section 30
    { '<leader>r', group = '[R]un: buffer / REPL' }, -- Section 27
    { '<leader>y', group = '[Y]ank file paths' }, -- Section 30
    { '<leader>l', group = '[L]SP panel (+ LaTeX in tex buffers)' }, -- Sections 28/35
    { '<leader>x', group = 'Trouble ([X])' },
    { '<leader>m', group = '[M]ake (CMake)' },
    { '<leader>F', group = '[F]un' },
    { '<leader>R', group = '[R]EST client' },
    { '<leader>a', group = '[A]rchive file (harpoon)' }, -- Section 38
    { 'gz', group = 'mini.surround: gza/gzd/gzf/gzr...' }, -- gz prefix: s is taken by flash
  },
}

-- [[ Colorscheme ]]
-- You can easily change to a different colorscheme.
-- Change the name of the colorscheme plugin below, and then
-- change the command under that to load whatever the name of that colorscheme is.
--
-- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
vim.pack.add { gh 'Mofiqul/dracula.nvim' }

-- Load the colorscheme here.
-- Like many other themes, this one has different styles, and you could load
-- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
vim.cmd.colorscheme 'dracula'

-- Colores del wallpaper (matugen). Si el archivo no existe, queda dracula.
local colors_ok, colors = pcall(require, 'oryxos-colors')
local palette = colors_ok and type(colors) == 'table' and type(colors.palette) == 'table' and colors.palette or {}
local function apply_oryxos_colors()
  if colors_ok and type(colors) == 'table' and type(colors.apply) == 'function' then pcall(colors.apply) end
end
apply_oryxos_colors()

-- File icons (dependency of lualine and bufferline)
-- Used to be the real nvim-tree/nvim-web-devicons plugin here, set up
-- eagerly before mini.icons could mock it (see the mini.nvim block
-- further down for why the mock exists). Measured with --startuptime:
-- nvim-web-devicons' icons_by_file_extension table alone cost 30-110ms
-- of real startup time on every launch, just from being a much bigger
-- static table than mini.icons carries. Moving mini.icons' setup + its
-- mock_nvim_web_devicons() call up to run BEFORE lualine/bufferline means
-- they pick up the mock instead, and the real plugin isn't needed at all.
vim.pack.add { gh 'nvim-mini/mini.nvim' }
if vim.g.have_nerd_font then
  require('mini.icons').setup()
  MiniIcons.mock_nvim_web_devicons()
end

-- Status line
vim.pack.add { gh 'nvim-lualine/lualine.nvim' }
require('lualine').setup {
  options = {
    theme = (colors_ok and type(colors) == 'table' and colors.lualine) or 'dracula-nvim',
    globalstatus = true, -- one statusline for the whole layout instead of one per split
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = {
      'branch',
      { 'diff', symbols = { added = ' ', modified = ' ', removed = ' ' } },
    },
    lualine_c = {
      { 'filename', path = 1 }, -- relative path, not just the bare filename
      {
        -- Recording a macro is easy to forget about -- this makes it
        -- impossible to miss.
        function()
          local reg = vim.fn.reg_recording()
          return reg == '' and '' or '󰑋 @' .. reg
        end,
        color = { fg = palette.red or '#ff5555', gui = 'bold' }, -- matugen red
      },
    },
    lualine_x = {
      -- LSP progress is fidget.nvim's job (Section 6) -- it already
      -- shows this with its own animated spinner. Duplicating it here
      -- too would just be the same information twice.
      { 'diagnostics', symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' } },
      'filetype',
      {
        -- Name(s) of the LSPs attached to the buffer: with
        -- 39 languages in play, knowing WHO is diagnosing (pyright
        -- vs ruff vs sonarlint) saves more than one scare. Matugen purple.
        function()
          local names = {}
          for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
            table.insert(names, client.name)
          end
          return #names > 0 and '󰌢 ' .. table.concat(names, ',') or ''
        end,
        color = { fg = palette.purple or '#bd93f9' },
      },
    },
    lualine_y = {
      -- Shows "n/N" while a search is active (e.g. after `/foo<CR>`), empty otherwise
      function()
        local sc = vim.fn.searchcount { maxcount = 999 }
        return (sc.total and sc.total > 0) and string.format('%d/%d', sc.current, sc.total) or ''
      end,
      'progress',
    },
    lualine_z = { 'location' },
  },
}

-- Buffer tabs
vim.pack.add { gh 'akinsho/bufferline.nvim' }
require('bufferline').setup {
  options = {
    diagnostics = 'nvim_lsp',
    -- Custom indicator instead of the default bare number: shows the
    -- LSP severity icon (matches the ones already used in lualine and
    -- vim.diagnostic.config in Section 2) next to the count.
    diagnostics_indicator = function(count, level)
      local icon = level:match 'error' and ' ' or ' '
      return icon .. count
    end,
    separator_style = 'slope',
    get_element_icon = function(element)
      local ok, devicons = pcall(require, 'nvim-web-devicons')
      if not ok then return end
      local icon, hl
      if element.directory then
        icon, hl = require('mini.icons').get('directory', 'default')
      elseif element.filetype and element.filetype ~= '' then
        icon, hl = devicons.get_icon_by_filetype(element.filetype, { default = true })
      end
      if not icon then
        icon, hl = devicons.get_icon(vim.fn.fnamemodify(element.path or '', ':t'), nil, { default = true })
      end
      return icon and (icon .. ' ') or icon, hl
    end,
    buffer_close_icon = '×',
    close_icon = '×',
    -- NOTE: deliberately NOT adding `offsets` to reserve space for
    -- Snacks.explorer() -- checked first, and it's a confirmed open bug
    -- (akinsho/bufferline.nvim#996): the explorer's filetype reports as
    -- `snacks_picker_list`, and even matching that exact string doesn't
    -- reliably trigger the offset per that report. Not shipping a fix I
    -- already know is broken.
  },
}

-- bufferline.setup() resets its own highlight groups after oryxos-colors
-- runs, so reapply matugen last to keep the palette authoritative. The
-- ColorScheme autocmd is registered after bufferline's own so it wins.
apply_oryxos_colors()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('OryxosColorsAfterBufferline', { clear = true }),
  callback = apply_oryxos_colors,
})

-- Start screen (only snacks.nvim's dashboard module, everything else off)
vim.pack.add { gh 'folke/snacks.nvim' }
require('snacks').setup {
  dashboard = {
    enabled = true,
    -- Custom ORYX header commented out: with winwidth(0) confirmed equal
    -- to &columns (192/192, so no hidden split eating space) and
    -- number/relativenumber/signcolumn already off by snacks' own
    -- default, the remaining offset wasn't something I could pin down
    -- from here -- falls back to snacks' own default header, which is
    -- tested upstream and centers correctly.
    -- preset = {
    --   header = [[
    --  ██████╗ ██████╗ ██╗   ██╗██╗  ██╗
    -- ██╔═══██╗██╔══██╗╚██╗ ██╔╝╚██╗██╔╝
    -- ██║   ██║██████╔╝ ╚████╔╝  ╚███╔╝
    -- ██║   ██║██╔══██╗  ╚██╔╝   ██╔██╗
    -- ╚██████╔╝██║  ██║   ██║   ██╔╝ ██╗
    --  ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝]],
    -- },
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
      -- Custom shortcuts: the language map and the external
      -- binary check are the first things you'll want on a new machine.
      -- 'l' and 'd' don't clash with the preset keys (f/n/g/r/s/c).
      -- On BARE items
      -- `gap` is a no-op -- snacks only distributes gap/padding to an
      -- item's CHILDREN (verified against its dashboard source). Grouping
      -- both rows as a section with children is what actually puts a
      -- blank line between them, matching the keys section above.
      {
        gap = 1,
        padding = 1,
        { icon = '󰘦 ', key = 'l', desc = 'Supported Languages', action = ':LangSupport' },
        { icon = '󰊚 ', key = 'd', desc = 'External Dependencies', action = ':CheckExternalDeps' },
      },
      { section = 'recent_files', limit = 5, padding = 1 },
      {
        -- Real git status of cwd, right on the dashboard. Cached for 60s
        -- (ttl) so reopening the dashboard repeatedly doesn't re-shell-out
        -- every time; only shows up at all inside a git repo.
        title = 'Git',
        section = 'terminal',
        enabled = function() return Snacks.git.get_root() ~= nil end,
        cmd = 'git status --short --branch --renames',
        height = 5,
        padding = 1,
        ttl = 60,
        indent = 3,
      },
      function()
        -- Custom instead of snacks' built-in `{ section = 'startup' }`:
        -- that one calls require('lazy.stats'), which doesn't exist here
        -- (vim.pack, not lazy.nvim) and would error every launch. This
        -- does the same job with vim.uv.hrtime() instead -- and doubles
        -- as living proof the lazy-loading work actually did something:
        -- watch this number when you open a plain file vs a .java one.
        local ms = startup_ms()
        return {
          align = 'center',
          text = { { string.format('⚡ loaded in %.0fms', ms), hl = 'footer' } },
        }
      end,
    },
  },
  explorer = { enabled = true },
  -- Renders actual images/PDFs inline via the Kitty Graphics Protocol --
  -- WezTerm is one of the three officially supported terminals for this
  -- (kitty, wezterm, ghostty), confirmed straight from snacks' own
  -- source. Also renders LaTeX math and Mermaid diagrams inline in
  -- markdown/tex/typst docs (useful for MATEM notes and the robot specs)
  -- -- see the new entries in :CheckExternalDeps for what each of those
  -- needs installed, since none of it is Mason-managed.
  image = { enabled = true },
  picker = {
    enabled = true,
    formatters = {
      file = { icon_width = 2 },
    },
    sources = {
      explorer = {
        hidden = true,
        ignored = true,
      },
    },
  },
  bigfile = { enabled = true }, -- auto-disables slow features (treesitter, etc) on huge files so nvim doesn't choke
  indent = { enabled = true }, -- indent guides, zero cost since snacks is already loaded
  input = { enabled = false },
  notifier = { enabled = false },
  quickfile = { enabled = true }, -- paints buffer content before slow plugins (LSP/treesitter) attach
  scroll = { enabled = true }, -- smooth scroll; was off due to a WezTerm split-pane rendering bug, now fixed
  statuscolumn = { enabled = false },
  -- words (reference-under-cursor highlighting) stays off: you already have
  -- a manual document_highlight autocmd wired up further down, and running
  -- both would double up.
  words = { enabled = false },
}

-- Replaces the command line, messages and popup menu (more invasive than the previous plugins)
vim.pack.add { gh 'MunifTanjim/nui.nvim', gh 'folke/noice.nvim' }
require('noice').setup {
  lsp = {
    progress = {
      -- BUG FIX: this defaults to true, which makes noice render its OWN
      -- LSP progress popup (view = 'mini', positioned row=-1 col="100%"
      -- -- top-right, confirmed straight from noice's source) at the
      -- same time fidget.nvim (Section 6) is already showing the same
      -- progress messages. Dracula doesn't theme the `NoiceMini`
      -- highlight group, so that unstyled popup rendered as a plain
      -- black box -- exactly the top-right black-box bug reported.
      -- fidget.nvim already owns this job; this was the duplicate.
      enabled = false,
    },
    signature = {
      -- Same bug, different pair: this also defaults to true with
      -- auto_open.trigger = true, so noice pops up its own signature
      -- help on every '(' -- at the same time blink.cmp's OWN
      -- `signature = { enabled = true }` (Section 8) does the exact
      -- same thing. blink.cmp's version is the one that actually
      -- coordinates its position with its own completion menu; noice's
      -- doesn't know that menu exists, so keeping both meant two
      -- independent popups fighting for the same space on every
      -- function call you typed.
      enabled = false,
    },
    override = {
      ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
      ['vim.lsp.util.stylize_markdown'] = true,
    },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    lsp_doc_border = true, -- was false: hover/signature docs looked plain without it
  },
}

-- Highlight todo, notes, etc in comments
vim.pack.add { gh 'folke/todo-comments.nvim' }
require('todo-comments').setup { signs = true }

-- [[ mini.nvim ]]
--  A collection of various small independent plugins/modules
-- (vim.pack.add + mini.icons setup already happened earlier, before
-- lualine/bufferline, so they'd pick up its nvim-web-devicons mock.)

-- Better Around/Inside textobjects
--
-- Examples:
--  - va)  - [V]isually select [A]round [)]paren
--  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
--  - ci'  - [C]hange [I]nside [']quote
require('mini.ai').setup {
  -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
  mappings = {
    around_next = 'aa',
    inside_next = 'ii',
  },
  n_lines = 500,
}

-- Add/delete/replace surroundings (brackets, quotes, etc.)
--
-- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
-- - sd'   - [S]urround [D]elete [']quotes
-- - sr)'  - [S]urround [R]eplace [)] [']
-- mini.surround with the gz prefix: its defaults (sa/sd/sr/sf/
-- sF/sh) coexist BADLY with flash.nvim (Section 22): flash maps 's'
-- bare, and Vim, with timeoutlen=300, cannot tell whether another
-- letter (surround) follows that 's' or it stands alone (flash) --
-- result: EVERY flash jump waited up to 300ms of indecision before painting labels.
-- The gz prefix (the same one LazyVim uses for this pair) removes the
-- ambiguity: 's' is left for flash alone (instant) and the full surround
-- feature lives in gz*:
--   gza iw)   add surroundings   gzd '    delete the quotes
--   gzr )'    replace           gzf/gzF jump to next/prev. pair
--   gzh       highlight the surroundings
require('mini.surround').setup {
  mappings = {
    add = 'gza',
    delete = 'gzd',
    find = 'gzf',
    find_left = 'gzF',
    highlight = 'gzh',
    replace = 'gzr',
  },
}

-- Auto-pairs for brackets/quotes (mini.pairs): ZERO plugin cost because
-- mini.nvim is already loaded (mini.icons). In kickstart it always sat as
-- an optional example, disabled; enabled here because with 35+ languages
-- you notice it daily. If it gets in the way somewhere: mini.pairs can be disabled per buffer.
require('mini.pairs').setup()

-- mini.move: move whole lines and selections without
-- cutting them -- Alt+j/Alt+k moves the line (or the whole visual
-- selection) up/down, Alt+h/Alt+l shifts blocks. Zero configuration (defaults
-- use Alt+hjkl) and zero collisions: flash uses s/S, <C-hjkl> navigates
-- windows, and nothing else in this config touches Alt.
require('mini.move').setup()

-- Smooth cursor movement + window open/close/resize + scroll animations.
-- Scroll was off because of a WezTerm <-> Neovim split-pane rendering
-- desync bug -- now fixed, so it's on like everything else here.
-- cursor animation disabled: smear-cursor.nvim (Section 22) replaces it
-- with its own animated cursor, and running both fights over the same
-- thing (confirmed via LazyVim's own smear-cursor module, which disables
-- this exact sub-module for this exact reason).
-- scroll ALSO disabled, same reasoning: snacks.scroll (Section 4) is
-- already animating the viewport. Both enabled at once is what caused
-- the scroll stutter (advances, snaps back, advances again, net-forward
-- slowly) -- two animators fighting to converge the same topline/winline
-- toward two independently-computed targets every frame.
require('mini.animate').setup { cursor = { enable = false }, scroll = { enable = false } }

-- ... and there is more!
--  Check out: https://github.com/nvim-mini/mini.nvim
