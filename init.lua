-- Captured before anything else runs so SECTION 4's dashboard can show real
-- elapsed startup time later. Not snacks.nvim's own built-in 'startup'
-- section -- that one hard-requires `lazy.stats`, which doesn't exist since
-- this config uses vim.pack, not lazy.nvim, and would error on every launch.
local nvim_start_time = vim.uv.hrtime()

--[[
  =====================================================================
  CONFIG: init.lua -- kickstart.nvim evolved by hand (vim.pack, 0.12+)
  =====================================================================

  SECTION MAP (search "SECTION n:" to jump):
    1  Options + leader + QoL          2  Basic keymaps and diagnostics
    3  vim.pack + build hooks          4  UI (dracula/lualine/bufferline/
                                          snacks/noice/mini/gitsigns)
    5  Telescope                       6  LSP (servers+Mason, roslyn, sonarlint)
                                        6B Languages without LSP (ASP/MiniZinc/BQN)
    7  DAP+neotest (lazy infra)        8  Java      9  CMake   10  conform
   11  blink.cmp + LuaSnip            12  Treesitter (+ community parsers)
   13  Per-language DAP               14  Dart      15  Competitest
   16  crates.nvim                    17  Editor extras (zen/lazygit/sessions)
   18  nvim-lint                      19  Trouble + colors
   20  Debugging Lua (osv)            21  :CheckExternalDeps
   22-23 flash + smear + rainbow + context     24  cellular-automaton
   25  satellite (scrollbar)          26  kulala (REST)
   27  Universal runner (<leader>rr)  28  LaTeX: :TexlabBuild/:TexlabForward
   29  Extra DAP: bash/kotlin/C#/swift          30  UI/UX: <leader>u/w/y
   31  Git: diffview.nvim             32  :LangSupport (map of the 37)
   33  Snippets for rare languages    34  :Skel file templates
   35  QoL + config maintenance

   ROUND 3 MAP:
   36  Treesitter textobjects          37  oil.nvim (fs as a buffer)
   38  harpoon (marked files)          39  yanky (paste history)
   40  quicker + TODOs                 41  lightbulb + ts-autotag
   42  Interactive SQL (dadbod)        43  Round 3 QoL (indent/pickers)
   44  Alternative colorschemes        45  :ConfigHealth
   46  Snippets: asm/SV/nim/zig        (+ ROUND 3 REFERENCE at the end)
   ROUND 12: 47  universal EN snippets + :Snips; 33B LaTeX
   ROUND 13: the whole file translated to English
   ROUND 14: Spanish gone everywhere (33B English-only; README too)
   ROUND 15: runtime-error fixes (gtags-cscope guard, tolerant clipboard)
   ROUND 16: freeze-proof clipboard (timeout 2 + no focus sync)

   ROUND 4: `bun add -g` replaces the `npm install -g` commands (mmdc,
   ansible-language-server, solhint) and ~/.bun/bin is prepended to
   $PATH (Section 1) so Neovim finds them.
   ROUND 5 ("not recognized" fixes): ~/.local/bin and the other user bins
   are prepended to $PATH (mojo via uv tool), credo runs as `mix credo`
   (guard/check fixed), the SonarLint LSP points at the real AUR binary
   (sonarlint-ls).
   ROUND 6: all user-facing text translated to English (dashboard,
   keymap descriptions, notifications, :LangSupport, :ConfigHealth...).
   The dashboard spacing bug was a snacks.nvim grouping issue: gap/padding
   only apply to an item's CHILDREN, so the two custom rows were glued.
   ROUND 7 (bun globals "not recognized"): bun's global bin dir depends on
   how bun itself was installed (`bun pm -g bin` prints it) -- with
   pacman's bun it is ~/.bun/bin, a dir pacman never adds to the SHELL's
   PATH, so mmdc/solhint/ansible-language-server are "command not found"
   in the terminal (Neovim already found them). Section 1 now honors
   BUN_INSTALL/BUN_INSTALL_BIN and checks PATH membership per-entry;
   install-deps.sh gained a section that installs them + fixes the PATH.
   ROUND 8 (Nushell): you run Nushell -- it ignores .profile/.bashrc (not
   POSIX), so the terminal-side PATH fix lives in
   ~/.config/nushell/env.nu: $env.PATH = ($env.PATH | prepend
   $"($nu.home-dir)/.bun/bin"). Verified with nu 0.115: env.nu loads in
   EVERY interactive session; Section 1's PATH prepend is shell-agnostic
   (Neovim launched from nu works the same). bun via pacman or paru/AUR
   link globals to the same ~/.bun/bin (the [extra] package ships no
   BUN_INSTALL/profile.d -- file list verified).
   ROUND 9 (clingo: neither paru nor uv can install it): verified with
   clingo 5.8.2 -- the PyPI wheel ships the solver as a Python MODULE
   (python -m clingo) with NO console-script entry points, so `uv tool
   install clingo`, `uvx clingo` and `pipx install clingo` all refuse
   ("no executables"/"no apps"), while the AUR package is a from-source
   C++ build with a long-broken PKGBUILD (and no official-repo package
   either, checked via packages.archlinux.org). install-deps.sh sec.3 now
   installs a dedicated venv + a `clingo` shim in ~/.local/bin (exec
   python -m clingo), verified end-to-end solving a real .lp; Neovim
   needs nothing new (Section 1 has prepended ~/.local/bin since ROUND 5).
   ROUND 10 ("the languages were there -- why can't I see them?"): no
   language was ever removed -- the 37 all live in Sections 6/6B/32. What
   disappeared was the VIEW: :LangSupport printed its 37-row matrix to
   the message area (nvim_echo), which noice/cmdline truncate and which
   :messages wipes on every restart. It now opens a real scrollable
   window (all 37 rows, q to close); README.md documents the full map.
   ROUND 14 ("better that nothing survives -- absolutely everything
   in English"): the end of the Spanish story. Rounds 12-13 had left
   five Spanish theorem snippets in 33B (teo/lema/def/dem/nota) for the
   documents you used to write in Spanish; they are gone now, together
   with their "(ES)" tags and the ES/EN split of the :Snips viewer
   (plain totals and a trigger/description table remain). Every snippet
   in this config is English: friendly-snippets + Sections 33/33B/46/
   47. The language settings followed: ltex grammar checks 'en-US' and
   spell is English-only. README.md was translated too -- the whole
   kit (init.lua + install-deps.sh + README.md) is English-only now
   (rounds 12-13 history: changelog at the bottom).
   ROUND 15 (two runtime errors on Arch + Wayland):
   "Gtags-cscope: This vim does not include cscope support." --
   GNU Global's plugin prints this whenever a cscope-less editor
   sources it, and Neovim never had cscope. Section 1 pre-sets the
   plugin's own guard so it stays silent, keeping gtags.vim (the
   plain `global` CLI integration, no cscope needed) working.
   "clipboard: error: Nothing is copied" -- wl-paste reports an
   EMPTY Wayland clipboard as stderr + exit 1, and Nvim surfaces
   that on every read of an empty + register. Section 1 installs
   an empty-tolerant clipboard provider (wl-clipboard / xsel /
   xclip) whose paste treats "empty" as a value, not an error.
   ROUND 16 ("nvim freezes when I go to another window"): Nvim runs
   the provider's paste command synchronously inside every read of
   the + register, and yanky's focus sync read it TWICE per window
   switch -- a hung wl-paste/xclip (dead compositor, SSH-forwarded
   X11, wedged clipboard manager) froze the editor for good. Two
   fixes: Section 1 bounds every provider read with `timeout 2`,
   and Section 39 turns yanky's focus sync off (the ring keeps
   everything yanked inside Neovim; external copies just no longer
   auto-join it -- one line to re-enable, now safe).

  Custom commands: :CheckExternalDeps :MznRun :RunFile :RunREPL :Skel
  :LangSupport :TexlabBuild :TexlabForward :ConfigStats :ConfigReload :PackUpdate
  :ConfigHealth :Rename :Snips   (+ :DBUI/:DBUIToggle in SQL files)
  Maintenance:       :lua vim.pack.update()  updates every plugin

  If something breaks: :checkhealth first; <leader>sh searches the built-in help.
  Resources: https://learnxinyminutes.com/docs/lua/  -  :help lua-guide
]]

-- ============================================================
-- SECTION 1: OPTIONS
-- Core Neovim settings, leaders, options, basic keymaps, basic autocmds
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- [ROUND 15] GNU Global (pacman -S global) drops gtags-cscope.vim into
  -- /usr/share/vim/vimfiles/plugin/. Neovim has no cscope support at all
  -- (has('cscope') == 0), so whenever that plugin reaches the runtimepath
  -- it prints "Gtags-cscope: This vim does not include cscope support."
  -- at startup. Pre-setting the plugin's own guard variable (its FIRST
  -- check, before the message) makes it exit silently; gtags.vim -- the
  -- plain `global` CLI integration, which needs no cscope -- is untouched.
  -- If you also use plain Vim and see the message there, add to ~/.vimrc:
  --   let g:loaded_gtags_cscope = 1
  vim.g.loaded_gtags_cscope = 1

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]
  --  See `:help vim.o`
  -- NOTE: You can change these options as you wish!
  --  For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- Relative numbers ON now: they multiply the value of 5j/dk and of
  -- flash.nvim jumps (Section 22). <leader>tr turns them off on the fly if
  -- you don't like them (the only "opinionated" preference in this pass).
  vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  --  Schedule the setting after `UiEnter` because it can increase startup-time.
  --  Remove this option if you want your OS clipboard to remain independent.
  --  See `:help 'clipboard'`
  --  [ROUND 15] Reading an EMPTY system clipboard no longer errors out.
  --  On an empty clipboard wl-paste (wl-clipboard) exits 1 with "Nothing is
  --  copied" and xclip fails with "Error: target STRING not available";
  --  Nvim's provider reports every failed read as "clipboard: error: ..."
  --  (yanky's ring sync, `p` with an empty clipboard, getreg('+') all read
  --  it). g:clipboard below keeps Nvim's own copy commands and only wraps
  --  the PASTE commands in `sh -c '... 2>/dev/null || true'`: an empty
  --  clipboard then reads as an empty register instead of erroring.
  --  CAVEAT (verified the hard way): paste entries MUST stay argv lists,
  --  not Lua functions -- a funcref paste entry silently breaks the
  --  yank -> clipboard sync (yanks stop reaching wl-copy/xclip; setreg
  --  still works, so it is easy to miss). tmux/SSH/macOS/Windows/Termux
  --  fall through to Nvim's built-in auto-detection untouched.
  --  [ROUND 16] A HUNG clipboard tool must never wedge the editor: Nvim
  --  runs the provider's paste command SYNCHRONOUSLY inside every read
  --  of the + register (`p`, :reg, getreg('+') -- and, before this
  --  round, yanky's focus sync read it TWICE per window switch). A
  --  wl-paste/xclip/xsel that never exits (dead clipboard owner,
  --  SSH-forwarded X11 whose selection owner is gone, a wedged
  --  clipboard manager) froze Neovim for good: "switch to another
  --  window, come back, nothing responds". Every paste below is now
  --  bounded by `timeout 2` (coreutils, always present on Arch; the
  --  executable() guard covers exotic hosts) -- a hung read costs at
  --  most 2 seconds and returns an empty register instead of forever.
  --  Copy commands stay unwrapped ON PURPOSE: the X11/Wayland
  --  selection owner must stay alive serving the data, and killing it
  --  with a timeout would make the copied content evaporate.
  local paste_argv = function(tool)
    local prefix = vim.fn.executable('timeout') == 1 and 'timeout 2 ' or ''
    return { 'sh', '-c', prefix .. tool .. ' 2>/dev/null || true' }
  end
  if vim.env.WAYLAND_DISPLAY and vim.fn.executable('wl-copy') == 1 and vim.fn.executable('wl-paste') == 1 then
    vim.g.clipboard = {
      name = 'wl-clipboard (empty-tolerant + hang-proofed, rounds 15-16)',
      copy = {
        ['+'] = { 'wl-copy', '--type', 'text/plain' },
        ['*'] = { 'wl-copy', '--primary', '--type', 'text/plain' },
      },
      paste = {
        ['+'] = paste_argv('wl-paste --no-newline'),
        ['*'] = paste_argv('wl-paste --no-newline --primary'),
      },
      cache_enabled = 1,
    }
  elseif vim.env.DISPLAY and vim.fn.executable('xsel') == 1 then
    vim.g.clipboard = {
      name = 'xsel (empty-tolerant + hang-proofed, rounds 15-16)',
      copy = {
        ['+'] = { 'xsel', '--nodetach', '-i', '-b' },
        ['*'] = { 'xsel', '--nodetach', '-i', '-p' },
      },
      paste = {
        ['+'] = paste_argv('xsel -o -b'),
        ['*'] = paste_argv('xsel -o -p'),
      },
      cache_enabled = 1,
    }
  elseif vim.env.DISPLAY and vim.fn.executable('xclip') == 1 then
    vim.g.clipboard = {
      name = 'xclip (empty-tolerant + hang-proofed, rounds 15-16)',
      copy = {
        ['+'] = { 'xclip', '-quiet', '-i', '-selection', 'clipboard' },
        ['*'] = { 'xclip', '-quiet', '-i', '-selection', 'primary' },
      },
      paste = {
        ['+'] = paste_argv('xclip -o -selection clipboard'),
        ['*'] = paste_argv('xclip -o -selection primary'),
      },
      cache_enabled = 1,
    }
  end
  vim.schedule(function()
    vim.o.clipboard = 'unnamedplus'
  end)

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  --  See `:help 'list'`
  --  and `:help 'listchars'`
  --
  --  Notice listchars is set using `vim.opt` instead of `vim.o`.
  --  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  --   See `:help lua-options`
  --   and `:help lua-guide-options`
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true

  -- ==================== QoL added in this pass ====================
  -- No swapfiles: with undofile (above) you already have persistent
  -- history; .swp files only add "swap file already exists" when reopening.
  vim.o.swapfile = false
  -- Visual block selections past the end of line (edit in short columns
  -- without <C-v> stopping at the EOL).
  vim.o.virtualedit = 'block'
  -- Command-line completion with a floating menu (wildmenu + pum).
  vim.o.wildoptions = 'pum'
  -- Rounded borders for ALL floats (LSP hover, signatures, etc) -- same
  -- style the diagnostics (Section 2) and noice already had.
  -- Requires Neovim 0.11+ (this config already requires 0.12 for vim.pack).
  vim.o.winborder = 'rounded'

  -- (round 4/5/7) User binary directories at the front of the session $PATH.
  -- EVERY executable() guard in this file depends on this -- round 4
  -- only covered ~/.bun/bin:
  --   ~/.local/bin    `uv tool install` (mojo/mojo-lsp-server/mblack
  --                   live there) + `go install`. Arch does NOT add
  --                   it on its own (unlike Debian) and uv only
  --                   SUGGESTS it when installing: without this Neovim
  --                   inherits a PATH without the dir and "does not
  --                   recognize" those installs.
  --   ~/.bun/bin      binaries from `bun add -g` (mmdc, solhint,
  --                   ansible-language-server) -- npm put them in /usr/bin,
  --                   bun does NOT. (round 7, verified with bun 1.3): the
  --                   global bin dir is NOT hardcoded -- it depends on HOW
  --                   bun itself was installed; `bun pm -g bin` prints
  --                   yours. pacman's bun links to ~/.bun/bin, but pacman
  --                   never adds it to the SHELL's PATH (bun's curl
  --                   installer would) -> "command not found" in the
  --                   terminal while Neovim works. If BUN_INSTALL or
  --                   BUN_INSTALL_BIN move the dir, both are honored
  --                   below -- no need to spawn bun at startup.
  --   ~/.cargo/bin    `cargo install asm-lsp` (rustup usually has it already).
  --   ~/.mix/escripts `mix escript.install` (credo's other install route).
  --   ~/.elan/bin     lean-lang.org's installer (the AUR's elan-bin installs
  --                   to /usr/bin; this covers the other case).
  -- Idempotent (no-op if already there) and only if the dir exists.
  -- (round 8) Shell-agnostic: this mutates THIS Neovim session's env
  -- directly, so it behaves the same launched from bash, zsh or Nushell
  -- (your shell) -- what env.nu does only affects nu itself.
  if vim.env.PATH then
    -- (win32) the PATH separator is ';' on Windows: joining with ':' would
    -- fuse every entry into one broken PATH for child processes
    local pathsep = vim.fn.has 'win32' == 1 and ';' or ':'
    local user_bins = {
      '~/.local/bin',
      '~/.bun/bin',
      '~/.cargo/bin',
      '~/.mix/escripts',
      '~/.elan/bin',
    }
    -- (round 7) bun's real global bin dir: BUN_INSTALL_BIN overrides it
    -- outright, BUN_INSTALL relocates ~/.bun -- ask both env vars.
    if vim.env.BUN_INSTALL_BIN and vim.env.BUN_INSTALL_BIN ~= '' then
      table.insert(user_bins, vim.env.BUN_INSTALL_BIN)
    end
    if vim.env.BUN_INSTALL and vim.env.BUN_INSTALL ~= '' then
      table.insert(user_bins, vim.env.BUN_INSTALL .. '/bin')
    end
    for _, dir in ipairs(user_bins) do
      local d = vim.fn.expand(dir)
      -- (round 7 fix) exact per-entry membership: the old `PATH:find(d)`
      -- matched SUBSTRINGS, so an entry like ~/.bun/bin-extra made the
      -- check believe ~/.bun/bin was already present.
      if vim.uv.fs_stat(d) and not (pathsep .. vim.env.PATH .. pathsep):find(pathsep .. d .. pathsep, 1, true) then
        vim.env.PATH = d .. pathsep .. vim.env.PATH
      end
    end
  end

  -- (round 2) :grep with ripgrep when available: same power as telescope's
  -- live_grep but with output to the native quickfix (navigable with
  -- ]q/[q, built-in since 0.11). --smart-case respects the
  -- ignorecase/smartcase configured above. Without rg in $PATH, the
  -- system grep stays as it always was.
  if vim.fn.executable 'rg' == 1 then
    vim.o.grepprg = 'rg --vimgrep --smart-case'
    vim.o.grepformat = '%f:%l:%c:%m'
  end
end

-- Relative-number toggle: belongs to the option above, but lives
-- in the <leader>t ([T]oggle) group, next to zen/markdown/blame/inlay hints.
vim.keymap.set('n', '<leader>tr', function()
  vim.o.relativenumber = not vim.o.relativenumber
end, { desc = '[T]oggle [R]elativenumber' })

-- ============================================================
-- SECTION 2: KEYMAPS
-- basic keymaps
-- ============================================================
do
  -- [[ Basic Keymaps ]]
  --  See `:help vim.keymap.set()`

  -- Clear highlights on search when pressing <Esc> in normal mode
  --  See `:help hlsearch`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  -- Diagnostic Config & Keymaps
  --  See `:help vim.diagnostic.Opts`
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
  -- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
  -- is not what someone will guess without a bit more experience.
  --
  -- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
  -- or just use <C-\><C-n> to exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- TIP: Disable arrow keys in normal mode
  -- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
  -- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
  -- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
  -- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

  -- Keybinds to make split navigation easier.
  --  Use CTRL+<hjkl> to switch between windows
  --
  --  See `:help wincmd` for a list of all window commands
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  -- Same, but usable directly from terminal mode -- jump straight from an
  -- open terminal to an adjacent split without exiting terminal mode first.
  vim.keymap.set('t', '<C-h>', '<C-\\><C-n><C-w>h', { desc = 'Move focus to the left window' })
  vim.keymap.set('t', '<C-l>', '<C-\\><C-n><C-w>l', { desc = 'Move focus to the right window' })
  vim.keymap.set('t', '<C-j>', '<C-\\><C-n><C-w>j', { desc = 'Move focus to the lower window' })
  vim.keymap.set('t', '<C-k>', '<C-\\><C-n><C-w>k', { desc = 'Move focus to the upper window' })

  -- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
  -- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
  -- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
  -- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
  -- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

  -- [[ Basic Autocommands ]]
  --  See `:help lua-guide-autocommands`

  -- Highlight when yanking (copying) text
  --  Try it with `yap` in normal mode
  --  See `:help vim.hl.on_yank()`
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function()
      vim.hl.on_yank()
    end,
  })
end

-- ============================================================
-- SECTION 3: PLUGIN MANAGER INTRO
-- vim.pack intro, build hooks
-- ============================================================
do
  -- [[ Intro to `vim.pack` ]]
  -- `vim.pack` is a new plugin manager built into Neovim,
  --  which provides a Lua interface for installing and managing plugins.
  --
  --  See `:help vim.pack`, `:help vim.pack-examples` or the
  --  excellent blog post from the creator of vim.pack and mini.nvim:
  --  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
  --
  --  To inspect plugin state and pending updates, run
  --    :lua vim.pack.update(nil, { offline = true })
  --
  --  To update plugins, run
  --    :lua vim.pack.update()
  --
  --
  --  Throughout the rest of the config there will be examples
  --  of how to install and configure plugins using `vim.pack`.
  --
  --  In this section we set up some autocommands to run build
  --  steps for certain plugins after they are installed or updated.

  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then
        output = 'No output from build command.'
      end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then
        return
      end

      if name == 'telescope-fzf-native.nvim' then
        -- (win32) MinGW ships make as mingw32-make; run_build spawns the
        -- command through libuv, so a plain `make` .cmd shim cannot run
        -- here -- the real mingw32-make.exe can
        local make = vim.fn.executable 'make' == 1 and 'make'
          or (vim.fn.executable 'mingw32-make' == 1 and 'mingw32-make' or nil)
        if make then
          run_build(name, { make }, ev.data.path)
        end
        return
      end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then
          run_build(name, { 'make', 'install_jsregexp' }, ev.data.path)
        end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then
          vim.cmd.packadd 'nvim-treesitter'
        end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

---Because most plugins are hosted on GitHub, you can use the helper
---function to have less repetition in the following sections.
---@param repo string
---@return string
local function gh(repo)
  return 'https://github.com/' .. repo
end

-- ============================================================
-- SECTION 4: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================
do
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
      map('n', ']h', function()
        gs.nav_hunk 'next'
      end, { desc = 'Git: next hunk' })
      map('n', '[h', function()
        gs.nav_hunk 'prev'
      end, { desc = 'Git: previous hunk' })
      -- Actions on hunks (':Gitsigns ...' instead of direct functions so
      -- they work the same in visual mode with line counts)
      map({ 'n', 'v' }, '<leader>hs', ':Gitsigns stage_hunk<CR>', { desc = 'Git [H]unk [S]tage' })
      map({ 'n', 'v' }, '<leader>hr', ':Gitsigns reset_hunk<CR>', { desc = 'Git [H]unk [R]eset' })
      map('n', '<leader>hS', gs.stage_buffer, { desc = 'Git: [S]tage whole buffer' })
      map('n', '<leader>hR', gs.reset_buffer, { desc = 'Git: [R]eset whole buffer' })
      map('n', '<leader>hu', gs.undo_stage_hunk, { desc = 'Git: [u]ndo stage hunk' })
      map('n', '<leader>hp', gs.preview_hunk, { desc = 'Git: [p]review hunk' })
      map('n', '<leader>hb', function()
        gs.blame_line { full = true }
      end, { desc = 'Git: line [b]lame' })
      map('n', '<leader>hd', gs.diffthis, { desc = 'Git: [d]iff vs index' })
      map('n', '<leader>hD', function()
        gs.diffthis '~'
      end, { desc = 'Git: [D]iff vs last commit' })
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
      { 'gz', group = 'mini.surround: gza/gzd/gzf/gzr...' }, -- round 3, flash fix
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
      theme = 'dracula-nvim',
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
          color = { fg = '#ff5555', gui = 'bold' }, -- dracula red
        },
      },
      lualine_x = {
        -- LSP progress is fidget.nvim's job (Section 6) -- it already
        -- shows this with its own animated spinner. Duplicating it here
        -- too would just be the same information twice.
        { 'diagnostics', symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' } },
        'filetype',
        {
          -- (round 2) Name(s) of the LSPs attached to the buffer: with
          -- 37 languages in play, knowing WHO is diagnosing (pyright
          -- vs ruff vs sonarlint) saves more than one scare. Dracula purple.
          function()
            local names = {}
            for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
              table.insert(names, client.name)
            end
            return #names > 0 and '󰌢 ' .. table.concat(names, ',') or ''
          end,
          color = { fg = '#bd93f9' },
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
      -- NOTE: deliberately NOT adding `offsets` to reserve space for
      -- Snacks.explorer() -- checked first, and it's a confirmed open bug
      -- (akinsho/bufferline.nvim#996): the explorer's filetype reports as
      -- `snacks_picker_list`, and even matching that exact string doesn't
      -- reliably trigger the offset per that report. Not shipping a fix I
      -- already know is broken.
    },
  }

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
        -- (round 2) Custom shortcuts: the language map and the external
        -- binary check are the first things you'll want on a new machine.
        -- 'l' and 'd' don't clash with the preset keys (f/n/g/r/s/c).
        -- (round 6 fix -- the "badly formatted" report): on BARE items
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
          enabled = function()
            return Snacks.git.get_root() ~= nil
          end,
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
          local ms = (vim.uv.hrtime() - nvim_start_time) / 1e6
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
  -- (round 3) mini.surround with the gz prefix: its defaults (sa/sd/sr/sf/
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

  -- (round 2) mini.move: move whole lines and selections without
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
end

-- ============================================================
-- SECTION 5: SEARCH & NAVIGATION
-- Telescope setup, keymaps, LSP picker mappings
-- ============================================================
do
  -- [[ Fuzzy Finder (files, lsp, etc) ]]
  --
  -- Telescope is a fuzzy finder that comes with a lot of different things that
  -- it can fuzzy find! It's more than just a "file finder", it can search
  -- many different aspects of Neovim, your workspace, LSP, and more!
  --
  -- There are lots of other alternative pickers (like snacks.picker, or fzf-lua)
  -- so feel free to experiment and see what you like!
  --
  -- The easiest way to use Telescope, is to start by doing something like:
  --  :Telescope help_tags
  --
  -- After running this command, a window will open up and you're able to
  -- type in the prompt window. You'll see a list of `help_tags` options and
  -- a corresponding preview of the help.
  --
  -- Two important keymaps to use while in Telescope are:
  --  - Insert mode: <c-/>
  --  - Normal mode: ?
  --
  -- This opens a window that shows you all of the keymaps for the current
  -- Telescope picker. This is really useful to discover what Telescope can
  -- do as well as how to actually do it!

  ---@type (string|vim.pack.Spec)[]
  local telescope_plugins = {
    gh 'nvim-lua/plenary.nvim',
    gh 'nvim-telescope/telescope.nvim',
    gh 'nvim-telescope/telescope-ui-select.nvim',
  }
  if vim.fn.executable 'make' == 1 then
    table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim')
  end

  -- NOTE: You can install multiple plugins at once
  vim.pack.add(telescope_plugins)

  -- See `:help telescope` and `:help telescope.setup()`
  require('telescope').setup {
    -- You can put your default mappings / updates / etc. in here
    --  All the info you're looking for is in `:help telescope.setup()`
    --
    defaults = {
      mappings = {
        i = { ['<c-enter>'] = 'to_fuzzy_refine' },
      },

      file_ignore_patterns = { '%.git/' },
    },

    -- BUG FIX from this pass: `live_grep` was sitting as a TOP-LEVEL key
    -- of setup(), where telescope never looks (and it warns "unknown config
    -- key" in :messages). Its place is inside `pickers` -- there it applies:
    -- grep includes hidden files (dotfiles) just like find_files.
    pickers = {
      find_files = {
        hidden = true,
      },
      live_grep = {
        additional_args = function()
          return { '--hidden' }
        end,
      },
    },

    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }

  -- Enable Telescope extensions if they are installed
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

  -- See `:help telescope.builtin`
  local builtin = require 'telescope.builtin'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<leader>sF', function()
    builtin.find_files { hidden = true, no_ignore = true }
  end, { desc = '[S]earch [F]iles (ignoring gitignore)' })
  vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
  vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
  vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
  vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
  vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })
  vim.keymap.set('n', '<leader>e', function()
    Snacks.explorer()
  end, { desc = 'File [E]xplorer' })

  -- Add Telescope-based LSP pickers when an LSP attaches to a buffer.
  -- If you later switch picker plugins, this is where to update these mappings.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf

      -- Find references for the word under your cursor.
      vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })

      -- Jump to the implementation of the word under your cursor.
      -- Useful when your language has ways of declaring types without an actual implementation.
      vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })

      -- Jump to the definition of the word under your cursor.
      -- This is where a variable was first declared, or where a function is defined, etc.
      -- To jump back, press <C-t>.
      vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })

      -- Fuzzy find all the symbols in your current document.
      -- Symbols are things like variables, functions, types, etc.
      vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })

      -- Fuzzy find all the symbols in your current workspace.
      -- Similar to document symbols, except searches over your entire project.
      vim.keymap.set(
        'n',
        'gW',
        builtin.lsp_dynamic_workspace_symbols,
        { buffer = buf, desc = 'Open Workspace Symbols' }
      )

      -- Jump to the type of the word under your cursor.
      -- Useful when you're not sure what type a variable is and you want to see
      -- the definition of its *type*, not where it was *defined*.
      vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
    end,
  })

  -- Override default behavior and theme when searching
  vim.keymap.set('n', '<leader>/', function()
    -- You can pass additional configuration to Telescope to change the theme, layout, etc.
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = '[/] Fuzzily search in current buffer' })

  -- It's also possible to pass additional configuration options.
  --  See `:help telescope.builtin.live_grep()` for information about particular keys
  vim.keymap.set('n', '<leader>s/', function()
    builtin.live_grep {
      grep_open_files = true,
      prompt_title = 'Live Grep in Open Files',
    }
  end, { desc = '[S]earch [/] in Open Files' })

  -- Shortcut for searching your Neovim configuration files
  vim.keymap.set('n', '<leader>sn', function()
    builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true }
  end, { desc = '[S]earch [N]eovim files' })
end

-- ============================================================
-- SECTION 6: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================
do
  -- Neovim has no built-in .nu -> 'nu' filetype detection (unlike .py, .rs,
  -- etc). Without this, env.nu/config.nu never get filetype 'nu', which
  -- means the `nushell` LSP entry below (and the 'nu' treesitter parser)
  -- never trigger no matter how they're configured -- this is almost
  -- certainly why the LSP wasn't starting.
  vim.filetype.add { extension = { nu = 'nu' } }
  -- OpenTofu's own `.tofu` extension (for files meant to be OpenTofu-only,
  -- distinct from the shared `.tf`) isn't built into Neovim yet -- same
  -- category of gap as `.nu` above. Mapped to the `terraform` filetype so
  -- tofu_ls (below) attaches to it the same as regular .tf files.
  vim.filetype.add { extension = { tofu = 'terraform' } }

  -- Same kind of gap as .nu/.tofu above, for the new languages:
  -- extensions Neovim does not detect out of the box (or detects differently).
  -- .mojo  -> Mojo (Modular)            .bqn -> BQN
  -- .mzn   -> MiniZinc                  .wgsl-> WGSL (WebGPU shaders)
  -- .hcl   -> generic HCL (Nomad etc; .tf is already detected as terraform)
  -- .sol   -> Solidity                  .qs  -> Q# (QDK)
  -- .zon   -> zig build files (build.zig.zon) -- sintaxis Zig
  vim.filetype.add {
    extension = {
      mojo = 'mojo',
      bqn = 'bqn',
      mzn = 'minizinc',
      wgsl = 'wgsl',
      hcl = 'hcl',
      sol = 'solidity',
      qs = 'qsharp',
      zon = 'zig',
    },
  }

  -- [[ LSP Configuration ]]
  -- Brief aside: **What is LSP?**
  --
  -- LSP is an initialism you've probably heard, but might not understand what it is.
  --
  -- LSP stands for Language Server Protocol. It's a protocol that helps editors
  -- and language tooling communicate in a standardized fashion.
  --
  -- In general, you have a "server" which is some tool built to understand a particular
  -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
  -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
  -- processes that communicate with some "client" - in this case, Neovim!
  --
  -- LSP provides Neovim with features like:
  --  - Go to definition
  --  - Find references
  --  - Autocompletion
  --  - Symbol Search
  --  - and more!
  --
  -- Thus, Language Servers are external tools that must be installed separately from
  -- Neovim. This is where `mason` and related plugins come into play.
  --
  -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
  -- and elegantly composed help section, `:help lsp-vs-treesitter`

  -- Useful status updates for LSP.
  vim.pack.add { gh 'j-hui/fidget.nvim' }
  require('fidget').setup {}

  --  This function gets run when an LSP attaches to a particular buffer.
  --    That is to say, every time a new file is opened that is associated with
  --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
  --    function will be executed to configure the current buffer
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      -- NOTE: Remember that Lua is a real programming language, and as such it is possible
      -- to define small helper and utility functions so you don't have to repeat yourself.
      --
      -- In this case, we create a function that lets us more easily define mappings specific
      -- for LSP related items. It sets the mode, buffer and description for us each time.
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      -- Rename the variable under your cursor.
      --  Most Language Servers support renaming across files, etc.
      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

      -- Execute a code action, usually your cursor needs to be on top of an error
      -- or a suggestion from your LSP for this to activate.
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

      -- WARN: This is not Goto Definition, this is Goto Declaration.
      --  For example, in C this would take you to the header.
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --    See `:help CursorHold` for information about when this is executed
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      -- The following code creates a keymap to toggle inlay hints in your
      -- code, if the language server you are using supports them
      --
      -- This may be unwanted, since they displace some of your code
      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>th', function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
        end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  -- Needed before `servers` below, since jsonls/yamlls call require('schemastore') at table-construction time.
  vim.pack.add { gh 'b0o/SchemaStore.nvim' }

  -- nvim-ansible: sets the filetype to `yaml.ansible` for playbooks/roles
  -- (detected via path patterns like tasks/roles/handlers, or `hosts:`/
  -- `tasks:` content) so ansiblels (below) actually attaches -- without
  -- this, ansiblels silently never attaches to a plain `.yml` (confirmed:
  -- this is a real, commonly-hit gotcha in ansible-language-server's own
  -- issue tracker, not a hypothetical). This CAN'T be lazy-loaded like
  -- everything else in this file: its whole job is deciding the filetype
  -- in the first place, which has to happen before any FileType event
  -- could possibly fire to trigger a lazy load. Same author as nvim-jdtls/
  -- nvim-dap-python/nvim-dap-go, already trusted elsewhere in this file.
  vim.pack.add { gh 'mfussenegger/nvim-ansible' }

  -- helm-ls.nvim: same category as nvim-ansible above -- sets the filetype
  -- to `helm` for chart template files (and a distinct `yaml.helm-values`
  -- for values.yaml specifically) so the RIGHT LSP attaches to each. This
  -- is the actual fix for the Helm/yamlls false-positive problem flagged
  -- earlier: yamlls stops attaching to templates/*.yaml once their
  -- filetype isn't `yaml` anymore, and helm_ls (in the servers table
  -- below) takes over there instead -- it understands the Go-template
  -- syntax AND internally forwards the parts it can to yaml-language-
  -- server for real schema validation (confirmed straight from helm-ls's
  -- own README, not just highlighting). values.yaml keeps BOTH yamlls and
  -- helm_ls attached on purpose (pure YAML there, benefits from both).
  -- Recommended over the older towolf/vim-helm per helm-ls's own docs,
  -- which specifically flags vim-helm as causing problems outside lazy.nvim.
  vim.pack.add { gh 'qvalentin/helm-ls.nvim' }
  require('helm-ls').setup {}
  -- Recommended by helm-ls.nvim's own README for correctly handling
  -- wrapped lines -- scoped to just `helm` buffers, not global, so it
  -- doesn't change how conceal works anywhere else (markdown, etc).
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'helm',
    desc = 'helm-ls.nvim recommended conceallevel',
    callback = function()
      vim.wo.conceallevel = 2
    end,
  })

  -- Enable the following language servers
  --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
  --  See `:help lsp-config` for information about keys and how to configure
  -- (round 2) texlab settings computed on the fly: build with tectonic
  -- -- the same binary you already use for snacks.image, zero new
  -- dependencies -- instead of the default latexmk (which would ask for
  -- a full texlive). Forward search with zathura ONLY if it exists; if not,
  -- the setting is not even sent and :TexlabForward (Section 28) warns when used.
  local texlab_settings = (function()
    local s = {
      texlab = {
        build = {
          executable = 'tectonic',
          args = { '%f' },
          onSave = false, -- build on demand (<leader>lb), not on every save
        },
      },
    }
    if vim.fn.executable 'zathura' == 1 then
      s.texlab.forwardSearch = {
        executable = 'zathura',
        args = { '--synctex-forward', '%l:1:%f', '%p' },
      }
    elseif vim.fn.has 'win32' == 1 and vim.fn.executable 'SumatraPDF' == 1 then
      -- (win32) SumatraPDF is the synctex-capable viewer nvim-setup.sh
      -- installs; -reuse-instance keeps one window across every jump
      s.texlab.forwardSearch = {
        executable = 'SumatraPDF',
        args = { '-reuse-instance', '-forward-search', '%f', '%l' },
      }
    end
    return s
  end)()

  ---@type table<string, vim.lsp.Config>
  local servers = {
    -- --clang-tidy is the C/C++ equivalent of rust_analyzer's clippy setting
    -- above: without it clangd only flags compile errors, not lint-level
    -- issues (unused vars, modernize-*, bugprone-*, etc).
    clangd = { cmd = { 'clangd', '--clang-tidy', '--background-index' } },
    -- CONFIRMED legitimate, not dead weight: your real package list shows
    -- both `gopls` AND `delve` installed directly (not just `go` itself),
    -- which only makes sense if you're actually writing/debugging Go.
    gopls = {},
    pyright = {},
    -- phpactor over intelephense: fully open source and Mason-installable
    -- with no extra steps. intelephense is more feature-complete but its
    -- free tier is missing some premium features (paid license unlocks the
    -- rest) -- given php-cs-fixer and phpstan-bin (both fully free) are
    -- already in your package list, phpactor keeps the whole PHP stack
    -- license-free. Swap the key to `intelephense = {}` if you'd rather
    -- have the more complete (partially paid) one.
    phpactor = {},
    -- ruby_lsp (Shopify's, actively maintained) -- your package list has
    -- `ruby` and `rubocop` but no LSP at all yet.
    ruby_lsp = {},
    -- The rest of your package list, added on request. Lower confidence
    -- than gopls/phpactor/ruby_lsp above (no confirmed formatter/debugger
    -- alongside these, just the compiler/runtime) -- but all standard
    -- nvim-lspconfig entries, so no custom cmd needed for any of them.
    clojure_lsp = {}, -- pairs with `leiningen` in your package list
    elixirls = {}, -- the mature, AUR-packaged choice (`elixir-ls`). Elixir's
    -- own team is merging ElixirLS+NextLS+Lexical into a new official
    -- server called "Expert" (hit RC in March 2026), but it's too new for
    -- me to confirm solid Arch packaging or nvim-lspconfig support yet --
    -- worth revisiting in a few months.
    zls = {}, -- Zig -- note zls versions track zig versions closely; if it
    -- won't attach, check `zls --version` vs `zig version` compatibility first.
    nim_langserver = {}, -- confirmed correct key name straight from nvim-lspconfig
    vala_ls = {},
    ocamllsp = {}, -- OCaml -- installed via `opam install ocaml-lsp-server`,
    -- not pacman/AUR (you already have opam). Binary name is `ocamllsp`.
    denols = {}, -- nvim-lspconfig already auto-excludes ts_ls/eslint from
    -- deno projects and vice versa (confirmed in its own changelog), so
    -- this coexists with your existing TS/JS setup without extra config.
    hls = {}, -- Haskell. Your package list shows a huge haskell-* dependency
    -- chain, but that's the common signature of some OTHER app being
    -- written in Haskell and pulling in its libs, not necessarily you
    -- writing Haskell -- lower confidence than the rest here, included
    -- since you asked.
    -- OpenTofu, not terraformls: tofu_ls is OpenTofu's own dedicated LSP
    -- (maintained by the OpenTofu Core Team, a distinct project from
    -- HashiCorp's terraform-ls). Both would attach to the SAME .tf files
    -- if enabled together -- the exact double-LSP problem already found
    -- and fixed twice in this file (noice/fidget, noice/blink.cmp) -- so
    -- this is one or the other, not both. Picked tofu_ls since you're
    -- moving to OpenTofu; it's a compatible drop-in for existing .tf too.
    tofu_ls = {},
    -- Needs filetype `yaml.ansible` specifically, not plain `yaml` --
    -- nvim-ansible (added below, outside this table since it's an
    -- ftdetect plugin) sets that automatically. yamlls (already in this
    -- table for plain `yaml`) still attaches too on `yaml.ansible` buffers
    -- -- Neovim treats dotted filetypes as compound, so both fire; this is
    -- intentional/standard for Ansible, not a duplicate.
    ansiblels = {},
    -- Bridges to yaml-language-server internally for real schema
    -- validation on the parts of a chart template it can safely convert to
    -- plain YAML -- see the note above nvim-ansible/helm-ls.nvim for the
    -- full reasoning. `yaml-language-server` is the same binary Mason
    -- already installs for your `yamlls` entry, just referenced by name here.
    -- Confirmed Mason-manageable (helm-ls's own README: `:MasonInstall
    -- helm-ls`) -- auto-installs via `ensure_installed` below like
    -- everything else here, no manual paru install needed for this one.
    helm_ls = {
      settings = {
        ['helm-ls'] = {
          yamlls = { path = 'yaml-language-server' },
        },
      },
    },
    -- dartls is NOT here: flutter-tools.nvim (added below) configures it
    -- directly and explicitly warns against also setting it up via
    -- lspconfig -- doing both launches two dartls instances at once
    -- (confirmed as a real, reported bug in that plugin's own issue
    -- tracker, not just a theoretical concern).
    -- All of the above format via LSP fallback (already the default) --
    -- didn't wire up separate CLI formatters since I couldn't verify every
    -- exact conform.nvim key name with the same confidence as the rest of
    -- this file (learned that lesson from clang-format vs clang_format
    -- earlier). ocamllsp/zls/clojure-lsp/dartls/nim_langserver all
    -- implement textDocument/formatting natively, so this isn't a gap.
    rust_analyzer = {
      -- Prefer Mason's rust-analyzer (bypasses rustup's rust-analyzer shim,
      -- which is often slow to spawn or breaks if the active toolchain
      -- doesn't have the component installed -- a real problem when you're
      -- juggling host + cross targets). Falls back to whatever's on $PATH
      -- if Mason hasn't finished installing it yet (fresh machine), instead
      -- of hard-failing with ENOENT like the old hardcoded path did.
      cmd = (function()
        local mason_bin = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'bin', 'rust-analyzer')
        if vim.uv.fs_stat(mason_bin) then
          return { mason_bin }
        end
        return { 'rust-analyzer' }
      end)(),
      -- NOTE on cross-compilation (aarch64/armv7/mipsel targets): this cmd
      -- fix is unrelated to rust-analyzer analyzing the WRONG target. That's
      -- controlled per-project, not here -- drop a `.cargo/config.toml` with
      -- `[build]\ntarget = "aarch64-unknown-linux-gnu"` (or whatever target)
      -- in the robot project's root, and both `cargo build` and
      -- rust-analyzer will pick it up automatically. Don't hardcode a target
      -- globally here or your non-embedded Rust projects break.
      settings = {
        ['rust-analyzer'] = {
          -- Default is `cargo check` on save, which only catches compile
          -- errors. This switches it to `cargo clippy`, which is a superset
          -- (still catches everything check does, plus lint warnings) --
          -- pure upside, same underlying command either way.
          check = { command = 'clippy' },
        },
      },
    },
    --
    -- Some languages (like typescript) have entire language plugins that can be useful:
    --    https://github.com/pmizio/typescript-tools.nvim
    --
    -- But for many setups, the LSP (`ts_ls`) will work just fine
    ts_ls = {},

    -- Added to actually cover your stack (HTML5/CSS/Tailwind/YAML/Node+Express/Java/C#/SQL/Angular) --
    -- the servers above were only C/C++/Go/Python/TS/Lua.
    html = {},
    cssls = {}, -- also handles .scss natively (same vscode-css-languageservice backend), so no separate scss server needed
    -- Assembly (x86/x86_64/ARM/RISC-V). Hover docs per instruction,
    -- completion, go-to-definition -- genuinely useful when learning asm
    -- from scratch, since you can query what each instruction does
    -- without leaving the file. Installed via `cargo install asm-lsp`
    -- (it's a Rust crate, not a pacman/AUR package -- you already have
    -- cargo). Optional per-project `.asm-lsp.toml` picks the assembler
    -- flavor (gas/nasm) and instruction set if the defaults guess wrong.
    asm_lsp = {},
    -- SchemaStore.nvim (added below, outside `servers`, then referenced
    -- here) gives these two real schema-backed validation for package.json,
    -- tsconfig.json, GitHub Actions workflows, docker-compose.yml, etc,
    -- instead of just generic JSON/YAML syntax checking.
    jsonls = {
      settings = { json = { schemas = require('schemastore').json.schemas(), validate = { enable = true } } },
    },
    yamlls = {
      settings = {
        yaml = {
          -- Must disable yamlls' own built-in schemaStore to use this
          -- plugin's (more complete, community-maintained) catalog instead.
          schemaStore = { enable = false, url = '' },
          schemas = require('schemastore').yaml.schemas(),
        },
      },
    },
    tailwindcss = {}, -- attaches on html/css/js/ts/jsx/tsx/vue/svelte; root-detects via tailwind.config.* or falls back to .git, so Tailwind v4's CSS-only config (NeoPlastic) still attaches fine
    bashls = {},
    -- Dockerfile/compose LSP -- you had the `dockerfile` treesitter parser
    -- (highlighting) but nothing providing diagnostics/completion for
    -- either file, relevant given the Podman/Docker work.
    dockerls = {},
    docker_compose_language_service = {},
    eslint = {}, -- pairs with your Node/Express projects; separate from ts_ls
    nushell = {}, -- built into nvim-lspconfig; runs `nu --lsp` using the `nu` binary you already have as your shell

    -- Java is handled by nvim-jdtls below instead of a bare LSP entry -- see
    -- the "[[ Java: nvim-jdtls ]]" block after this LSP loop. Per upstream
    -- docs, jdtls must NOT also be enabled via vim.lsp.enable('jdtls') when
    -- using nvim-jdtls's start_or_attach, so it's intentionally not a key here.

    -- MySQL. Requires a `.sqllsrc.json` at the project root or this won't
    -- attach at all (root_dir literally returns nil without it) -- you said
    -- you'll write that file yourself, so no default provided here.
    sqlls = {},

    -- Angular. nvim-lspconfig's bundled config already resolves
    -- @angular/language-service from the project's own node_modules (bun's
    -- default install layout is a normal node_modules dir, same as npm/pnpm,
    -- so this needs no special-casing) and falls back to Mason's own copy
    -- if the project doesn't have it. Needs angular.json or nx.json at the
    -- project root to attach.
    angularls = {},

    -- C# is now handled by roslyn.nvim below instead of omnisharp -- see
    -- the "[[ C# via Roslyn ]]" block after this LSP loop.

    -- ============ NEW LANGUAGES (the ones missing from your list) ============
    -- All names verified against nvim-lspconfig master (doc/configs.md)
    -- and the packages against Mason's registry (package.yaml -> neovim.lspconfig).

    -- PowerShell. Mason: 'powershell-editor-services'. The server needs the
    -- 'pwsh' runtime in $PATH (PSES is a PowerShell app): pacman -S powershell.
    -- Formatea via LSP (PSScriptAnalyzer integrado). Treesitter: parser 'powershell'.
    powershell_es = {},

    -- Solidity: the Nomic Foundation variant (the Hardhat team), actively
    -- maintained -- better than 'solidity_ls' (vscode-solidity, abandoned) or
    -- 'solidity' (needs an exact solc version). Mason:
    -- 'nomicfoundation-solidity-language-server'. Formateo: forge_fmt (conform).
    solidity_ls_nomicfoundation = {},

    -- Kotlin. Mason: 'kotlin-language-server'. Formateo: ktlint (conform).
    -- NOTE: this is fwcd's server; on huge Gradle projects it is slow on
    -- the first indexing -- normal, do not kill it while it indexes.
    kotlin_language_server = {},

    -- Scala (and therefore Chisel: Chisel's .scala files are plain Scala and
    -- Metals understands them via their build.sbt; the generated FIRRTL is
    -- not worth opening). NOT in Mason: `paru -S metals` (AUR --
    -- reviewed: coursier/cs is no longer needed at all). The nvim-metals
    -- plugin exists for extras (DAP against test suites, icons); the plain
    -- lspconfig metals already gives nav/completion/diagnostics, which is
    -- what matters. Formatting: scalafmt (conform; also in AUR).
    metals = {},

    -- Julia. Mason: 'julia-lsp' (LanguageServer.jl in Mason's own env).
    -- Honest warning: julials takes 30-60s on the FIRST start (Julia's JIT);
    -- subsequent ones are faster. Formatting: runic (Runic.jl, conform).
    julials = {},

    -- Swift (+ C-family when compile_commands.json exists). NOT in Mason:
    -- sourcekit-lsp ships with the Swift toolchain (AUR: `paru -S swift-bin`
    -- -- Swift is NOT in the official repos). Formats via LSP. Treesitter
    -- treesitter 'swift'.
    sourcekit = {},

    -- SystemVerilog. Mason: 'svlangserver' (npm, from imc-trading). Verible
    -- (verible-ls, Google) is the alternative -- svlangserver has better
    -- sequences/assertions support. Formatting: 'verible' (conform, runs
    -- verible-verilog-format). Parser: 'systemverilog' (gmlarumbe).
    svlangserver = {},

    -- WGSL (WebGPU shaders; Bevy's too). Mason: 'wgsl-analyzer'.
    -- Also installable via cargo. Treesitter parser: 'wgsl'.
    wgsl_analyzer = {},

    -- LaTeX. Mason: 'texlab'. The :TexlabBuild / :TexlabForward commands
    -- (compile with tectonic and synctex->zathura jump) are really
    -- implemented in Section 28, with <leader>lb / <leader>lf in tex
    -- buffers. Formatting: latexindent (conform, ships with texlive).
    -- Snacks.image already renders inline LaTeX math (Section 4). If someday
    -- you want IDE-style build+viewer integration: vimtex is the step.
    texlab = { settings = texlab_settings },

    -- Grammar/style for prose (LanguageTool, offline), in English since
    -- round 14 ('language' accepts BCP47 'en-US', 'en-GB'...). Only
    -- attaches in tex/markdown/gitcommit, never in code.
    -- If it over-highlights: settings.ltex.disabledRules or drop the entry.
    ltex = {
      settings = { ltex = { language = 'en-US' } },
    },

    -- Mojo. NOT in Mason: since Mojo 1.0 the official language distribution
    -- is the `mojo` PyPI package, installed with `uv tool install mojo`:
    -- it leaves in ~/.local/bin (a dir Section 1 prepends to $PATH) the
    -- `mojo` compiler, `mojo-lsp-server`, `mojo-lldb` / `lldb-dap`
    -- (debugger) and `mojo format` (verified against 1.1.0; the old
    -- `curl get.modular.com | sh` + `modular install mojo` route only
    -- officially supported Ubuntu/Fedora and its CLI is deprecated).
    -- Formatting: mojo_format (conform). Parser: .so compiled by hand by
    -- nvim-setup.sh (:TSInstall mojo cannot work, see Section 12).
    -- NOTE: Mojo 1.x REMOVED `fn` -- everything is `def` now (a textual
    -- compilador: "'fn' has been removed; use 'def' instead").
    mojo = {},

    -- Racket. NOT in Mason: `raco pkg install racket-langserver` (you need
    -- racket: pacman -S racket). Treesitter parser 'racket' (official).
    racket_langserver = {},

    -- Prolog (SWI-Prolog). NOT in Mason: the LSP is a swipl PACK:
    --   swipl -g "pack_install(lsp_server)."
    -- (see :CheckExternalDeps). Attaches to prolog buffers if 'swipl' exists.
    prolog_ls = {},

    -- Ruff as an LSP: LIVE diagnostics while you type (pyright only gives
    -- the type ones). pyright=types/hover, ruff=lint+imports -- the modern
    -- standard pair (the one LazyVim ships). Its hover is turned off so K
    -- keeps giving pyright's (ruff would return rule docs, not the type).
    -- Mason: 'ruff' (you also have it system-wide; whichever is found is used).
    ruff = {
      capabilities = { textDocument = { hoverProvider = false } },
    },

    -- Special Lua Config, as recommended by neovim help docs
    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if
            path ~= vim.fn.stdpath 'config'
            and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
          then
            return
          end
        end

        client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
              '${3rd}/luv/library',
              '${3rd}/busted/library',
            }),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }

  vim.pack.add {
    gh 'neovim/nvim-lspconfig',
    gh 'mason-org/mason.nvim',
    gh 'mason-org/mason-lspconfig.nvim',
    gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
  }

  -- Automatically install LSPs and related tools to stdpath for Neovim
  -- Custom registry added for Roslyn (C#): it isn't in Mason's core registry yet.
  require('mason').setup {
    registries = {
      'github:mason-org/mason-registry',
      'github:Crashdummyy/mason-registry',
    },
  }

  -- Ensure the servers and tools above are installed
  --
  -- To check the current status of installed tools and/or manually install
  -- other tools, you can run
  --    :Mason
  --
  -- You can press `g?` for help in this menu.

  -- Servers whose binary Mason does NOT install (the value is the binary
  -- to look for in $PATH). It serves two purposes: (a) excluding them
  -- from ensure_installed so mason-tool-installer does not warn while
  -- searching for packages that do not exist, and (b) the loop below
  -- only enables these if the binary is present -- so a machine without
  -- the tool degrades silently instead of spitting ENOENT errors on that filetype.
  --   nushell            -> the LSP travels inside the `nu` binary
  --   mojo               -> mojo-lsp-server (uv tool, into ~/.local/bin)
  --   sourcekit          -> sourcekit-lsp (Swift toolchain, AUR swift-bin)
  --   metals             -> `paru -S metals` (AUR; cs/coursier no longer needed)
  --   racket_langserver  -> `raco pkg install racket-langserver`
  --   prolog_ls          -> `swipl -g "pack_install(lsp_server)."`
  local unmanaged = {
    nushell = 'nu',
    mojo = 'mojo-lsp-server',
    sourcekit = 'sourcekit-lsp',
    metals = 'metals',
    racket_langserver = 'racket',
    prolog_ls = 'swipl',
  }
  local mason_bin_dir = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'bin')
  local ensure_installed = {}
  for name in pairs(servers) do
    if not unmanaged[name] then
      table.insert(ensure_installed, name)
    end
  end
  vim.list_extend(ensure_installed, {
    -- Only list tools here that AREN'T already a key in `servers` above.
    -- 'pyright' and 'rust-analyzer' were duplicated here before -- harmless
    -- (mason-tool-installer just skips already-covered entries) but dead weight.
    'stylua', -- Lua formatter, not an LSP, so it has no entry in `servers`
    'roslyn', -- C# LSP, from the Crashdummyy registry above; see roslyn.nvim block below
    'jdtls', -- Java LSP, not in `servers` -- managed by nvim-jdtls's start_or_attach below
    'java-debug-adapter', -- jdtls bundle: enables debugging (see nvim-jdtls block)
    'java-test', -- jdtls bundle: enables test class/method runners (see nvim-jdtls block)
    'debugpy', -- Python debug adapter, used by nvim-dap-python further down (codelldb installs via mason-nvim-dap.nvim instead)
    'shfmt', -- bash formatter, used by conform (Section 10)
    'sql-formatter', -- SQL formatter, used by conform (Section 10) as 'sql_formatter'
    'shellcheck', -- bash linter, used by nvim-lint (Section 18)
    'hadolint', -- Dockerfile linter, used by nvim-lint (Section 18)
    'js-debug-adapter', -- Node/Chrome debug adapter, used directly (no wrapper plugin) in Section 13
  })

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  -- Config for all of them; enable only the available ones (see the
  -- `unmanaged` comment above). Mason's bin also counts as "present", in
  -- case one of these ever enters the registry.
  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    local bin = unmanaged[name]
    if not bin or vim.fn.executable(bin) == 1 or vim.uv.fs_stat(vim.fs.joinpath(mason_bin_dir, bin)) then
      vim.lsp.enable(name)
    end
  end

  -- [[ C# via Roslyn ]]
  -- Requires: the .NET SDK installed system-wide (`sudo pacman -S dotnet-sdk`
  -- on Arch) so the `dotnet` command exists -- this is outside Mason/Neovim's
  -- control and roslyn.nvim will just fail health checks without it.
  -- roslyn.nvim manages its own vim.lsp.enable('roslyn') internally, so it's
  -- intentionally NOT a key in the `servers` table above.
  -- Lazy: the plugin only loads the first time you open a .cs file.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'cs',
    once = true,
    desc = 'Load roslyn.nvim',
    callback = function()
      vim.pack.add { gh 'seblyng/roslyn.nvim' }
      require('roslyn').setup {}
    end,
  })
  -- First time in a C# project: run `:MasonInstall roslyn`, then `:checkhealth roslyn`
  -- to confirm dotnet + the server binary are both found.

  -- [[ Lean 4: lean.nvim ]]
  -- The officially recommended path for Lean 4: nvim-lspconfig does not
  -- even ship a Lean 4 entry on purpose (only the obsolete 'lean3ls' from
  -- Lean 3), because lean.nvim manages the whole server via elan/lake.
  -- vim.g.lean_config is the new API (the old .setup() is deprecated and
  -- the plugin auto-activates on opening .lean files). Requires 'elan'
  -- installed (see :CheckExternalDeps) -- each project's toolchain is
  -- resolved by the project's own lakefile/lean-toolchain.
  -- Lazy: BufReadPre/BufNewFile *.lean fire BEFORE the buffer is read,
  -- so the plugin is already loaded when FileType lean arrives and it
  -- attaches to the first file too (with plain FileType you would miss it).
  -- The tree-sitter-lean parser (community) is registered in Section 12.
  -- Infoview: <localleader>i on a .lean with mappings = true.
  vim.g.lean_config = { mappings = true }
  vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
    pattern = '*.lean',
    once = true,
    desc = 'Load lean.nvim',
    callback = function()
      vim.pack.add { gh 'Julian/lean.nvim' }
    end,
  })
end

do
  -- [[ SonarLint: multi-language static analysis, on top of your existing LSPs ]]
  -- Real caveat, stated plainly: sonarlint.nvim has 6+ competing GitHub
  -- forks with no clear maintained winner, and its original README (still)
  -- says "work in progress, API likely to change". Going straight to the
  -- original source (schrieveslaach's GitLab repo, which every fork
  -- mirrors) instead of picking one of the forks -- vim.pack.add's `src`
  -- takes any git URL, not just GitHub, so this doesn't need the `gh()`
  -- helper. The API is verified against that real README (setup with
  -- server.cmd + filetypes; -stdio / -analyzers flags exactly as in their
  -- examples). What cannot be tested here is the full startup of the
  -- server -- if :LspInfo shows no `sonarlint` attached, check
  -- `:CheckExternalDeps` (sonarlint + java).
  --
  -- (round 5 FIX -- the one from your "it does not recognize me" report):
  -- the cmd used 'sonarlint-language-server', which is the name of
  -- SonarSource's official zip and of Mason's package -- BUT the AUR
  -- sonarlint-ls package installs the launcher as /usr/bin/sonarlint-ls
  -- (the sources of its PKGBUILD ship a file literally named
  -- "sonarlint-ls"). With the wrong name the server never started:
  -- :LspInfo showed no sonarlint even with the package installed.
  -- Now the real binary is detected -- AUR first, Mason/manual as a
  -- fallback -- and with neither one the plugin does not load at all
  --
  -- Analyzer jars are globbed instead of hardcoded: confirmed directly
  -- from how the Arch/AUR `sonarlint-ls` package lays things out --
  -- binary at /usr/bin/sonarlint-ls, analyzers under
  -- /usr/share/java/sonarlint-ls/analyzers/*.jar. Globbing means this
  -- keeps working if that package updates its analyzer set later. Si
  -- came from Mason, the jars live in mason/share/sonarlint-analyzers
  -- (per the plugin's own README) and the glob below acts as a fallback.
  local sonarlint_bin = vim.fn.executable 'sonarlint-ls' == 1 and 'sonarlint-ls'
    or (vim.fn.executable 'sonarlint-language-server' == 1 and 'sonarlint-language-server')
  if sonarlint_bin then
    vim.pack.add { { src = 'https://gitlab.com/schrieveslaach/sonarlint.nvim' } }
    local sonarlint_analyzers = vim.fn.glob('/usr/share/java/sonarlint-ls/analyzers/*.jar', true, true)
    if #sonarlint_analyzers == 0 then
      sonarlint_analyzers = vim.fn.glob(
        vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'share', 'sonarlint-analyzers', '*.jar'),
        true,
        true
      )
    end
    local sonarlint_cmd = { sonarlint_bin, '-stdio', '-analyzers' }
    vim.list_extend(sonarlint_cmd, sonarlint_analyzers)
    require('sonarlint').setup {
      server = { cmd = sonarlint_cmd },
      filetypes = {
        'python',
        'c',
        'cpp',
        'java',
        'javascript',
        'typescript',
        'javascriptreact',
        'typescriptreact',
        'php',
        'go',
        'html',
        'xml',
        'cs',
      },
    }
    -- Java projects need nvim-jdtls (already have it) attached for
    -- classpath resolution -- per sonarlint.nvim's own README, this should
    -- just work given jdtls is already wired up above.
  end
end

-- ============================================================
-- SECTION 6B: LANGUAGES WITHOUT A MATURE LSP (ASP, MiniZinc, BQN, Q#)
-- Honesty first: these four have no established language server today.
-- What CAN be genuinely given to them: highlighting (vim-syntax-clingo
-- for ASP; community treesitter parsers for BQN/Q# in Section 12),
-- commentstrings for gc/gcc, and a runner (:MznRun). No faking an LSP.
-- ============================================================
do
  -- [[ ASP = Answer Set Programming (clingo/potassco) ]]
  -- The syntax plugin LINKED from potassco.org/clingo itself
  -- ("Syntax highlighting is available for vim and emacs"): rkaminsk/
  -- vim-syntax-clingo, from clingo's maintainer. Marks *.lp and *.gringo
  -- as filetype 'gringo' with real highlighting + indentation.
  -- Loaded eagerly (not lazy) because its only job is ftdetect -- just
  -- like nvim-ansible above: it must load before any FileType event
  -- so it can make that decision itself.
  -- Note: .lp is ALSO used for Prolog sometimes -- if you open a .pl/.pro
  -- it is prolog, but an .lp that is Prolog: :setf prolog and done.
  vim.pack.add { gh 'rkaminsk/vim-syntax-clingo' }
  -- To solve a program: :term clingo % (or :MznRun below for MiniZinc).

  -- [[ MiniZinc: :MznRun ]]
  -- No LSP and no treesitter parser as of today. :MznRun compiles and
  -- solves the current buffer with the default solver and dumps output/
  -- errors to the quickfix (minizinc errors come as file:line:col and
  -- are navigable by eye inside the listing). Requires 'minizinc' in $PATH (CheckExternalDeps).
  vim.api.nvim_create_user_command('MznRun', function()
    local file = vim.fn.expand '%:p'
    if file == '' then
      vim.notify('MznRun: save the buffer first', vim.log.levels.WARN)
      return
    end
    vim.system({ 'minizinc', file }, { text = true }, function(res)
      vim.schedule(function()
        local lines = vim.split((res.stdout or '') .. (res.stderr or ''), '\n')
        lines = vim.tbl_filter(function(l)
          return l ~= ''
        end, lines)
        if #lines == 0 then
          table.insert(lines, '(minizinc returned nothing -- check :messages)')
        end
        vim.fn.setqflist({}, ' ', { title = 'minizinc ' .. file, lines = lines })
        vim.cmd 'copen'
      end)
    end)
  end, { desc = 'MiniZinc: solve the current buffer and see the result in the quickfix' })

  -- [[ BQN and Q# ]]
  -- BQN: no LSP; highlighting via the community tree-sitter-bqn (Section 12).
  -- Run it: :term bqn % (CBQN -- see CheckExternalDeps).
  -- Q#: Microsoft does not distribute its language server outside the
  -- QDK VS Code extension (microsoft/qsharp-compiler has it, but there is
  -- no standalone install); highlighting via the community tree-sitter-qsharp
  -- (Section 12). Compile: dotnet with the QDK. If an LSP ever ships
  -- standalone, the gap is one more entry in `servers` (Section 6).

  -- [[ Commentstrings for the filetypes Neovim does not know ]]
  -- Without this, gc/gcc/ado do not work in the new languages. Only set
  -- if the filetype has no commentstring of its own (nothing builtin is overridden).
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('commentstrings-exotic', { clear = true }),
    callback = function(ev)
      if vim.bo[ev.buf].commentstring ~= '' then
        return
      end
      local cs = {
        mojo = '# %s', -- Mojo comments like Python
        qsharp = '// %s',
        bqn = '# %s',
        minizinc = '%% %s', -- MiniZinc and ASP comment with %
        gringo = '%% %s',
        wgsl = '// %s',
        solidity = '// %s',
      }
      if cs[ev.match] then
        vim.bo[ev.buf].commentstring = cs[ev.match]
      end
    end,
  })
end

-- ============================================================
-- SECTION 7: DEBUGGING & TESTING INFRASTRUCTURE
-- Shared, idempotent lazy-loaders used by every per-language block below.
-- Declared at file scope (NOT inside a `do...end`, which would make them
-- invisible outside that block) so Java/Rust/C/C++/Python/Node/Lua can all
-- call the same one and only the first call actually does anything.
-- ============================================================
local dap_core_loaded = false
local function ensure_dap_core()
  if dap_core_loaded then
    return
  end
  dap_core_loaded = true
  vim.pack.add {
    gh 'mfussenegger/nvim-dap',
    gh 'rcarriga/nvim-dap-ui',
    gh 'nvim-neotest/nvim-nio', -- nvim-dap-ui dependency
    gh 'theHamsta/nvim-dap-virtual-text',
  }
  local dap, dapui = require 'dap', require 'dapui'
  dapui.setup {}
  require('nvim-dap-virtual-text').setup {}
  dap.listeners.after.event_initialized['dapui_config'] = dapui.open
  dap.listeners.before.event_terminated['dapui_config'] = dapui.close
  dap.listeners.before.event_exited['dapui_config'] = dapui.close
  vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: Start/Continue' })
  vim.keymap.set('n', '<F10>', dap.step_over, { desc = 'Debug: Step Over' })
  vim.keymap.set('n', '<F11>', dap.step_into, { desc = 'Debug: Step Into' })
  vim.keymap.set('n', '<F12>', dap.step_out, { desc = 'Debug: Step Out' })
  vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = '[D]ebug Toggle [B]reakpoint' })
  vim.keymap.set('n', '<leader>du', dapui.toggle, { desc = '[D]ebug Toggle [U]I' })
  -- (round 2) the three session controls that were missing outside
  -- F5-F12: terminate, pause and the REPL (to evaluate expressions and
  -- inspect variables while stopped at a breakpoint).
  vim.keymap.set('n', '<leader>dT', dap.terminate, { desc = '[D]ebug: [T]erminate session' })
  vim.keymap.set('n', '<leader>dp', dap.pause, { desc = '[D]ebug: [P]ause execution' })
  vim.keymap.set('n', '<leader>dr', dap.repl.toggle, { desc = '[D]ebug: toggle [R]EPL' })
end

local neotest_core_loaded = false
local function ensure_neotest_core()
  if neotest_core_loaded then
    return
  end
  neotest_core_loaded = true
  -- neotest-python's `dap` option and `<leader>nd` (debug nearest) both
  -- need dap loaded first.
  ensure_dap_core()

  -- [[ Neotest: unified test UI (summary sidebar, inline results, output panel) ]]
  -- All adapters loaded together here, the first time ANY of java/rust/
  -- python/js/ts/c/cpp is opened -- neotest.setup() wants the full adapter
  -- list upfront, it's not built to have adapters appended incrementally
  -- after the fact. Still a big win over the old always-eager version: a
  -- session that never touches a testable file never pays for any of this.
  -- Deps already installed: nvim-nio (dap core, above), plenary.nvim
  -- (telescope), nvim-treesitter parsers.
  -- FixCursorHold.nvim isn't included: it exists to decouple 'updatetime'
  -- from CursorHold, but yours is already set to 250ms (Section 1), so
  -- there's no problem here for it to solve, and it's an archived plugin.
  vim.pack.add {
    gh 'nvim-neotest/neotest',
    gh 'rcasia/neotest-java',
    gh 'rouge8/neotest-rust',
    gh 'fredrikaverpil/neotest-golang',
    gh 'nvim-neotest/neotest-python',
    gh 'nvim-neotest/neotest-jest',
    gh 'marilari88/neotest-vitest',
    gh 'orjangj/neotest-ctest',
  }

  -- Recommended by neotest-ctest's own README: cleans up inline diagnostic
  -- virtual text (collapses newlines/tabs from gtest/CTest failure output
  -- into a single line) without touching your global diagnostic config at
  -- Section 2 -- this only affects the "neotest" namespace specifically.
  vim.diagnostic.config({
    virtual_text = {
      format = function(diagnostic)
        return diagnostic.message:gsub('[\r\n\t%s]+', ' ')
      end,
    },
  }, vim.api.nvim_create_namespace 'neotest')

  require('neotest').setup {
    adapters = {
      require 'neotest-java' {},
      require 'neotest-rust' {},
      require 'neotest-golang' {},
      require 'neotest-python' {
        -- debugpy is the same one nvim-dap-python sets up, so <leader>nd
        -- (debug nearest test) uses the same adapter/env.
        dap = { justMyCode = false },
      },
      -- Both installed instead of picking one: each only activates in a
      -- project that has its own config file (jest.config.* vs
      -- vitest.config.*), so having both costs nothing and covers your
      -- Node/Express projects either way without guessing which you used.
      require 'neotest-jest' {},
      require 'neotest-vitest' {},
      -- GoogleTest/Catch2/doctest, run through CTest instead of a manually
      -- configured binary path. Needs your CMakeLists.txt to actually
      -- register tests via `gtest_discover_tests()` (or catch_discover_tests
      -- /etc) -- see the cmake-tools.nvim block below.
      require('neotest-ctest').setup {
        dap_adapter = 'codelldb', -- reuses the adapter registered in the Rust/C/C++ block below
      },
    },
  }

  local neotest = require 'neotest'
  vim.keymap.set('n', '<leader>nr', function()
    neotest.run.run()
  end, { desc = '[N]eotest [R]un nearest' })
  vim.keymap.set('n', '<leader>nf', function()
    neotest.run.run(vim.fn.expand '%')
  end, { desc = '[N]eotest run [F]ile' })
  vim.keymap.set('n', '<leader>nd', function()
    neotest.run.run { strategy = 'dap' }
  end, { desc = '[N]eotest [D]ebug nearest' })
  vim.keymap.set('n', '<leader>nS', function()
    neotest.run.stop()
  end, { desc = '[N]eotest [S]top' })
  vim.keymap.set('n', '<leader>ns', function()
    neotest.summary.toggle()
  end, { desc = '[N]eotest toggle [S]ummary' })
  vim.keymap.set('n', '<leader>no', function()
    neotest.output.open { enter = true }
  end, { desc = '[N]eotest show [O]utput' })
  vim.keymap.set('n', '<leader>np', function()
    neotest.output_panel.toggle()
  end, { desc = '[N]eotest toggle output [P]anel' })
  -- (round 2) watch: re-runs the nearest test every time you save --
  -- continuous feedback while you iterate on one specific test.
  vim.keymap.set('n', '<leader>nw', function()
    neotest.watch.toggle()
  end, { desc = '[N]eotest [W]atch nearest (re-run on save)' })
  -- One-time per machine: run :NeotestJava setup to let the adapter fetch
  -- its JUnit console launcher jar (it's not Mason-managed).
end

-- ============================================================
-- SECTION 8: JAVA -- nvim-jdtls
-- ============================================================
do
  -- [[ Java: nvim-jdtls ]] (lazy: nothing below loads until you open a .java file)
  -- Bare lspconfig `jdtls = {}` only gets you diagnostics/completion. This
  -- gets you organize-imports, extract variable/method/constant refactors,
  -- and real debugging + test running via nvim-dap -- what jdtls is actually
  -- for. Requires Python 3.9+ on $PATH for Mason's `jdtls` wrapper script
  -- (you already have Python installed for pyright/black/ruff, so this is
  -- almost certainly already satisfied).
  local jdtls_plugin_loaded = false

  -- Runs on every .java buffer (equivalent to ftplugin/java.lua, kept here
  -- so everything stays in this one file like the rest of your config).
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'java',
    desc = 'Start/attach nvim-jdtls',
    callback = function(event)
      if not jdtls_plugin_loaded then
        jdtls_plugin_loaded = true
        vim.pack.add { gh 'mfussenegger/nvim-jdtls' }
        ensure_dap_core()
        ensure_neotest_core()
      end

      local mason_packages = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'packages')
      local jdtls_dir = vim.fs.joinpath(mason_packages, 'jdtls')
      local jdebug_dir = vim.fs.joinpath(mason_packages, 'java-debug-adapter')
      local jtest_dir = vim.fs.joinpath(mason_packages, 'java-test')
      local lombok_jar = vim.fs.joinpath(jdtls_dir, 'lombok.jar')

      -- One workspace per project: mixing projects in the same jdtls
      -- workspace corrupts its cached state.
      local root_dir = vim.fs.root(0, { '.git', 'mvnw', 'gradlew', 'pom.xml', 'build.gradle', 'build.gradle.kts' })
      if not root_dir then
        return
      end
      local project_name = vim.fn.fnamemodify(root_dir, ':p:h:t')
      local workspace_dir = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'java-workspaces', project_name)

      -- Debug + test server bundles. Both dirs are empty (glob just returns
      -- {}) until Mason finishes installing java-debug-adapter/java-test,
      -- so this degrades gracefully on a fresh install instead of erroring.
      local bundles = {}
      vim.list_extend(
        bundles,
        vim.fn.glob(jdebug_dir .. '/extension/server/com.microsoft.java.debug.plugin-*.jar', true, true)
      )
      vim.list_extend(bundles, vim.fn.glob(jtest_dir .. '/extension/server/*.jar', true, true))

      require('jdtls').start_or_attach {
        cmd = {
          'jdtls', -- Mason's wrapper script; it resolves the equinox launcher jar
          -- and config_linux dir itself, so it survives jdtls version bumps.
          '-data',
          workspace_dir,
          '--jvm-arg=-javaagent:' .. lombok_jar, -- Lombok (@Getter/@Data/etc). Harmless if a project doesn't use it.
        },
        root_dir = root_dir,
        settings = {
          java = {
            signatureHelp = { enabled = true },
            completion = { favoriteStaticMembers = { 'org.junit.jupiter.api.Assertions.*' } },
          },
        },
        init_options = { bundles = bundles },
        on_attach = function(_, bufnr)
          require('jdtls').setup_dap { hotcodereplace = 'auto' }
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = bufnr, desc = 'Java: ' .. desc })
          end
          map('<leader>jo', require('jdtls').organize_imports, 'Organize Imports')
          map('<leader>jv', require('jdtls').extract_variable, 'Extract Variable')
          map('<leader>jc', require('jdtls').extract_constant, 'Extract Constant')
          map('<leader>jt', require('jdtls').test_class, 'Test Class')
          map('<leader>jn', require('jdtls').test_nearest_method, 'Test Nearest Method')
          vim.keymap.set('v', '<leader>jm', function()
            require('jdtls').extract_method(true)
          end, { buffer = bufnr, desc = 'Java: Extract Method' })
        end,
      }
    end,
  })
end

-- ============================================================
-- SECTION 9: CMAKE -- cmake-tools.nvim
-- ============================================================
do
  -- [[ cmake-tools.nvim: configure/build/run/debug CMake projects ]]
  -- neotest-ctest's own README calls this "highly recommended as a
  -- companion plugin" because neotest-ctest only RUNS tests through CTest,
  -- it doesn't compile anything. Without this (or doing it by hand on the
  -- command line), there's nothing for neotest-ctest to actually run.
  -- Lazy: loads the first time you open a .c/.cpp file, not on every start.
  local cmake_tools_loaded = false
  vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'c', 'cpp' },
    once = true,
    desc = 'Load cmake-tools.nvim',
    callback = function()
      if cmake_tools_loaded then
        return
      end
      cmake_tools_loaded = true
      -- Depends on plenary.nvim, already installed above for telescope.
      vim.pack.add { gh 'Civitasv/cmake-tools.nvim' }
      require('cmake-tools').setup {
        cmake_generate_options = { '-DCMAKE_EXPORT_COMPILE_COMMANDS=1' },
        -- Symlinks compile_commands.json to the project root -- this is
        -- also exactly what clangd (Section 6) looks for, so configuring
        -- through here instead of by hand also improves clangd's accuracy
        -- for free.
        cmake_soft_link_compile_commands = true,
        cmake_regenerate_on_save = true, -- re-run CMake automatically when CMakeLists.txt changes
      }

      vim.keymap.set('n', '<leader>mg', '<cmd>CMakeGenerate<cr>', { desc = 'CMake: [G]enerate/configure' })
      vim.keymap.set('n', '<leader>mb', '<cmd>CMakeBuild<cr>', { desc = 'CMake: [B]uild' })
      vim.keymap.set('n', '<leader>mr', '<cmd>CMakeRun<cr>', { desc = 'CMake: [R]un target' })
      vim.keymap.set('n', '<leader>md', '<cmd>CMakeDebug<cr>', { desc = 'CMake: [D]ebug target' })
      vim.keymap.set('n', '<leader>mt', '<cmd>CMakeSelectBuildType<cr>', { desc = 'CMake: select build [T]ype' })
      vim.keymap.set('n', '<leader>ml', '<cmd>CMakeSelectLaunchTarget<cr>', { desc = 'CMake: select [L]aunch target' })
      -- NOTE: :CMakeDebug's own DAP integration should already default to
      -- codelldb, same as everything else here. If it doesn't pick it up
      -- automatically on your machine, `:help cmake-tools` documents the
      -- exact option name for pinning it -- I didn't find that confirmed in
      -- the current README, so I'm not guessing at the key name here.
    end,
  })
end

-- ============================================================
-- SECTION 10: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
  -- [[ Formatting ]]
  vim.pack.add { gh 'stevearc/conform.nvim' }

  -- Declared as a local table so format_on_save (below) can derive its
  -- filetype allowlist straight from it. Previously that allowlist was a
  -- separate hardcoded table that only had lua/python in it -- meaning
  -- rust/typescript/c/cpp/javascript were fully configured below but NEVER
  -- actually ran on save, only via manual <leader>f. Deriving it from this
  -- table means adding a new filetype here is the only step needed.
  local formatters_by_ft = {
    rust = { 'rustfmt' },
    lua = { 'stylua' },
    typescript = { 'prettierd', 'prettier', stop_after_first = true },
    javascript = { 'prettierd', 'prettier', stop_after_first = true },
    -- BUG FIX from this pass + modernization: 'ruff' is NO LONGER a
    -- valid conform id (it was removed; today it is ruff_fix / ruff_format /
    -- ruff_organize_imports) -- the old "ruff" silently failed on every
    -- save. ruff's canonical chain replaces isort+black: a single binary
    -- (which you already have), and ruff_format is black-compatible by
    -- design. To go back to isort+black: { 'isort', 'black' } and done.
    python = { 'ruff_organize_imports', 'ruff_format' },
    -- The binary AND conform's builtin formatter id are both 'clang-format'
    -- (hyphenated -- matches lua/conform/formatters/clang-format.lua in
    -- conform's source). Plain 'clang' is the compiler, not a formatter,
    -- and would just fail; 'clang_format' (underscore) also doesn't match.
    c = { 'clang-format' },
    cpp = { 'clang-format' },
    -- Added for your full-stack web work
    html = { 'prettierd', 'prettier', stop_after_first = true },
    css = { 'prettierd', 'prettier', stop_after_first = true },
    scss = { 'prettierd', 'prettier', stop_after_first = true }, -- prettier handles scss; without its own entry, format-on-save silently skips .scss
    json = { 'prettierd', 'prettier', stop_after_first = true },
    yaml = { 'prettierd', 'prettier', stop_after_first = true },
    sh = { 'shfmt' },
    sql = { 'sql_formatter' },
    -- Both confirmed already on your system (php-cs-fixer, rubocop) --
    -- conform will just call them directly, no Mason install needed for
    -- either (they're already covered in :CheckExternalDeps).
    php = { 'php_cs_fixer' },
    ruby = { 'rubocop' },
    -- ============ Formatters for the new languages ============
    -- (dart/elixir/ocaml/haskell/swift/wgsl/powershell do NOT go here: their
    -- -- dartls, ElixirLS, ocamllsp, hls(ormolu), sourcekit, wgsl-analyzer,
    -- PSES -- implement textDocument/formatting and the 'fallback' above
    -- already picks them up. Lean/Racket/Prolog/BQN/ASP: no stable formatter.)
    terraform = { 'tofu_fmt' }, -- OpenTofu is what you use: `tofu fmt -` (conform ships it)
    kotlin = { 'ktlint' },
    scala = { 'scalafmt' }, -- works the same for Chisel (.scala)
    julia = { 'runic' }, -- Runic.jl: julia -e 'using Pkg; Pkg.add("Runic")'
    zig = { 'zigfmt' }, -- `zig fmt`; zls also formats via LSP, this one is instant
    mojo = { 'mojo_format' }, -- `mojo format` (uv tool install mojo)
    tex = { 'latexindent' }, -- ships with texlive (CheckExternalDeps)
    markdown = { 'prettierd', 'prettier', stop_after_first = true }, -- for the long specs
    solidity = { 'forge_fmt' }, -- only if you have foundry; otherwise it skips silently
    systemverilog = { 'verible' }, -- runs verible-verilog-format (AUR verible)
    nushell = { 'nufmt' }, -- nushell's official formatter (pip install nufmt)
    -- No entry for java/cs: jdtls and roslyn both implement
    -- textDocument/formatting, so lsp_format = 'fallback' below already
    -- formats them without needing a separate CLI tool.
  }

  require('conform').setup {
    notify_on_error = false,
    -- (round 2) vim.g.disable_autoformat turns format-on-save off on
    -- the fly with <leader>uf (Section 30), without editing this table or
    -- opening a dialog mid-save.
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat then
        return nil
      end
      if formatters_by_ft[vim.bo[bufnr].filetype] then
        return { timeout_ms = 500 }
      else
        return nil
      end
    end,
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
    },
    formatters_by_ft = formatters_by_ft,
  }

  vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
    require('conform').format { async = true }
  end, { desc = '[F]ormat buffer' })
end

-- ============================================================
-- SECTION 11: AUTOCOMPLETE & SNIPPETS
-- blink.cmp and luasnip setup
-- ============================================================
do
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

    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
    -- which automatically downloads a prebuilt binary when enabled.
    --
    -- By default, we use the Lua implementation instead, but you may enable
    -- the rust implementation via `'prefer_rust_with_warning'`
    --
    -- See `:help blink-cmp-config-fuzzy` for more information
    fuzzy = { implementation = 'lua' },

    -- Shows a signature help window while you type arguments for a function
    signature = { enabled = true },
  }
end

-- ============================================================
-- SECTION 12: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
  -- [[ Configure Treesitter ]]
  --  Used to highlight, edit, and navigate code
  --
  --  See `:help nvim-treesitter-intro`

  -- NOTE: You can also specify a branch or a specific commit
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

  -- [[ Community parsers: bqn, qsharp, lean (mojo out -- note below) ]]
  -- None of them is (yet) in nvim-treesitter's official registry (main).
  -- The supported extension point is the `User TSUpdate` autocmd: nvim-
  -- treesitter reloads its parser table -- losing mutations -- and
  -- re-fires this event on every install()/update()/get_available(), so
  -- the entries re-apply themselves always. With `queries = 'queries'`
  -- it copies the queries from the parser's own repo (real highlighting,
  -- not just parsing). They are registered WITHOUT a pinned revision
  -- (default branch) -- accepted in exchange for getting their fixes
  -- automatically. Installation verified against install.lua's code (main):
  -- without `revision` it uses `repo.branch or 'main'` for the GitHub
  -- tarball, and `tree-sitter build` compiles from the src/parser.c they ship.
  --   bqn    -> shnarazk/tree-sitter-bqn (the one linked from mlochbaum.github.io/BQN)
  --   qsharp -> bezpechno/tree-sitter-qsharp (crates.io: tree-sitter-qsharp)
  --   lean   -> Julian/tree-sitter-lean (same author as lean.nvim, Section 6)
  -- They need the 'tree-sitter' CLI -- already in the official repos
  -- (sudo pacman -S tree-sitter-cli).
  --
  -- (reviewed) MOJO IS NO LONGER REGISTERED and left the parser list
  -- below: HerringtonDarkholme/tree-sitter-mojo does not ship tree-sitter.json
  -- and its external scanner is C++ (src/scanner.cc), so `tree-sitter build`
  -- compiles ONLY parser.c and the link dies with "undefined reference to
  -- `tree_sitter_mojo_external_scanner_*'" -- exactly the error that
  -- shows up at startup. The .so is compiled by hand (cc parser.c +
  -- c++ scanner.cc) and left in
  -- stdpath('data')/site/parser/mojo.so with its queries: the attach
  -- autocmd below sees it via get_installed() and highlights like any
  -- official parser -- zero changes there.
  vim.api.nvim_create_autocmd('User', {
    pattern = 'TSUpdate',
    desc = 'Register community parsers (bqn/qsharp/lean)',
    callback = function()
      local parsers = require 'nvim-treesitter.parsers'
      parsers.bqn = {
        install_info = {
          url = 'https://github.com/shnarazk/tree-sitter-bqn',
          queries = 'queries',
        },
        tier = 2,
      }
      parsers.qsharp = {
        install_info = {
          url = 'https://github.com/bezpechno/tree-sitter-qsharp',
          queries = 'queries',
        },
        tier = 2,
      }
      parsers.lean = {
        install_info = {
          url = 'https://github.com/Julian/tree-sitter-lean',
          queries = 'queries',
        },
        tier = 2,
      }
    end,
  })

  -- Ensure basic parsers are installed
  local parsers = {
    'bash',
    'c',
    'diff',
    'html',
    'lua',
    'luadoc',
    'markdown',
    'markdown_inline',
    'query',
    'vim',
    'vimdoc',
    'python',
    'javascript',
    'typescript',
    'cpp',
    'rust',
    'go',
    -- Added to match your actual stack (Java/C# coursework, full-stack web, Docker/Podman, Rust Cargo.toml)
    'java',
    'c_sharp',
    'css',
    'json',
    'yaml',
    'toml',
    'dockerfile',
    'sql',
    'nu', -- Nushell: highlights env.nu / config.nu / any .nu scripts
    'helm', -- recommended by helm-ls.nvim for its extra highlighting features
    'scss', -- your shared robotlight/robottheme styles.scss; `css` alone doesn't cover scss syntax ($vars, nesting, @mixin)
    'asm', -- x86_64 assembly
    -- Added in this pass for the rest of your list (all verified against
    -- lua/nvim-treesitter/parsers.lua on the main branch):
    'tsx', -- .tsx: JSX/TSX -- WITHOUT it, .tsx files had no highlighting (silent bug: typescript only covers .ts)
    'nasm', -- NASM besides 'asm' GAS
    'dart',
    'elixir',
    'heex', -- heex = Phoenix templates
    'ocaml',
    'ocaml_interface',
    'haskell',
    'zig',
    'nim',
    'kotlin',
    'scala', -- scala cubre Chisel (.scala)
    'swift',
    'julia',
    'latex',
    'bibtex',
    'wgsl',
    'systemverilog',
    'hcl',
    'powershell',
    'solidity',
    'racket',
    'bqn',
    'qsharp',
    'lean', -- community ones: registered above via TSUpdate
    -- ('mojo' is NOT here: its .so is compiled by nvim-setup.sh
    -- -- see the long note above the TSUpdate autocmd)
  }
  -- Only install the ones this nvim-treesitter REALLY knows: get_available()
  -- fires TSUpdate (which adds the community ones above) and returns the
  -- final list. The old install() with an unknown name is a hard error --
  -- this filter makes it resilient to typos and to future renames.
  local available_parsers = require('nvim-treesitter').get_available()
  local to_install = vim.tbl_filter(function(p)
    return vim.tbl_contains(available_parsers, p)
  end, parsers)
  -- (win32) `tree-sitter build` compiles parser.c through the same
  -- compiler-discovery cargo uses, which looks for MSVC's cl.exe on
  -- Windows and finds nothing on a plain machine. nvim-setup.sh installs
  -- the WinLibs MinGW GCC there: pointing CC/CXX at gcc/g++ (only when
  -- they exist) makes every parser build normally.
  if vim.fn.has 'win32' == 1 and vim.fn.executable 'gcc' == 1 then
    vim.env.CC = 'gcc'
    vim.env.CXX = 'g++'
  end
  require('nvim-treesitter').install(to_install)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then
      return
    end
    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Treesitter folds (commented out before, now active):
    -- foldlevel=99 = everything open by default, so it changes NOTHING
    -- about what you see -- it only makes za/zA fold on demand and zR/zM
    -- do it globally. foldtext='' keeps the first line of the block
    -- visible under '+' (the modern minimal style). Only active where there is a parser.
    -- See `:help folds`
    vim.wo.foldmethod = 'expr'
    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo.foldtext = ''
    vim.wo.foldlevel = 99

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then
      vim.bo.indentexpr = "v:lua.require\'nvim-treesitter'.indentexpr()"
    end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then
        return
      end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function()
          treesitter_try_attach(buf, language)
        end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- ============================================================
-- SECTION 13: DEBUGGING -- RUST/C/C++/ZIG (codelldb), GO (delve), PYTHON (debugpy), NODE+CHROME (js-debug-adapter)
-- All lazy-load on their relevant FileType now (ensure_dap_core is the same
-- idempotent helper the Java block uses, defined before Section 6).
-- <F5>/<F10>/<F11>/<F12>/<leader>db/<leader>du work identically once
-- loaded -- no new keymaps needed here, same as before.
-- ============================================================
do
  -- [[ Rust / C / C++ via codelldb, bridged through mason-nvim-dap.nvim ]]
  -- mason-nvim-dap.nvim exists specifically so you don't hand-roll the
  -- `dap.adapters.codelldb = { type = 'server', executable = { command =
  -- <mason path> ... } }` boilerplate -- it resolves the Mason install path
  -- itself and ships a working default `dap.configurations` for codelldb
  -- (prompts for the path to your compiled binary) covering C/C/C++/Rust.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'rust', 'c', 'cpp', 'zig' },
    once = true,
    desc = 'Load codelldb DAP + neotest for Rust/C/C++/Zig',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
      require('mason-nvim-dap').setup {
        ensure_installed = { 'codelldb' },
        automatic_installation = true,
        handlers = {
          function(config)
            require('mason-nvim-dap').default_setup(config)
          end,
        },
      }
      -- codelldb debugs C/C++/Rust identically (LLDB under the hood). It
      -- needs debug symbols first: `cargo build` (not --release) or
      -- `gcc -g`/`g++ -g`, then <F5> prompts for the path to the binary.
      -- Zig: mason-nvim-dap ships no configuration for zig, so it is
      -- added by hand using the SAME codelldb adapter (LLDB debugs zig
      -- just fine: `zig build` leaves the binary in zig-out/bin/, with
      -- debug symbols by default in Debug/RelWithDebInfo mode).
      local dap = require 'dap'
      dap.configurations.zig = {
        {
          type = 'codelldb',
          request = 'launch',
          name = 'Zig: lanzar binario',
          program = function()
            return vim.fn.input('Binary path: ', vim.fn.getcwd() .. '/zig-out/bin/', 'file')
          end,
          cwd = '${workspaceFolder}',
          stopOnEntry = false,
        },
      }
      ensure_neotest_core()
    end,
  })

  -- [[ Go via delve ]]
  -- Your package list has `delve` (the `dlv` binary) installed directly --
  -- not just `go` -- so this isn't speculative. nvim-dap-go (leoluz's
  -- original) auto-configures dap.adapters.delve + dap.configurations.go
  -- from just `dlv` on $PATH, same "no manual adapter boilerplate" reasoning
  -- as mason-nvim-dap above. neotest-golang is the standard neotest
  -- adapter, and it hooks into the SAME debugpy-style dap strategy for
  -- <leader>nd once nvim-dap-go has registered the delve adapter.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'go',
    once = true,
    desc = 'Load delve DAP + neotest for Go',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'leoluz/nvim-dap-go' }
      require('dap-go').setup()
      ensure_neotest_core()
    end,
  })

  -- [[ Python via debugpy ]]
  -- nvim-dap-python over hand-rolling the adapter because it also gives you
  -- `require('dap-python').test_method()` / `.test_class()` to debug the
  -- pytest/unittest test under the cursor directly. neotest-python (in
  -- ensure_neotest_core) points at this same debugpy install for `<leader>nd`.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'python',
    once = true,
    desc = 'Load debugpy DAP + neotest for Python',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'mfussenegger/nvim-dap-python' }
      -- First time only: wait for `:Mason` to finish installing debugpy
      -- before this path exists.
      require('dap-python').setup(
        vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'packages', 'debugpy', 'venv', 'bin', 'python')
      )
      ensure_neotest_core()
    end,
  })

  -- [[ Node.js + Chrome via js-debug-adapter, WITHOUT nvim-dap-vscode-js ]]
  -- mxsdev/nvim-dap-vscode-js wraps vscode-js-debug and has a real history
  -- of breaking against current vscode-js-debug/Mason releases (breakpoints
  -- silently not binding, etc -- see mason-org/mason.nvim#1912, jay-babu/
  -- mason-nvim-dap.nvim#127). LazyVim itself dropped that wrapper for the
  -- same reason and talks to Mason's `js-debug-adapter` package directly --
  -- one less moving part that can go out of sync. This is that same
  -- direct approach.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'javascript', 'typescript', 'javascriptreact', 'typescriptreact' },
    once = true,
    desc = 'Load js-debug-adapter DAP + neotest for JS/TS',
    callback = function()
      ensure_dap_core()
      local dap = require 'dap'
      dap.adapters['pwa-node'] = {
        type = 'server',
        host = '127.0.0.1',
        port = '${port}',
        executable = {
          command = 'node',
          args = {
            vim.fs.joinpath(
              vim.fn.stdpath 'data',
              'mason',
              'packages',
              'js-debug-adapter',
              'js-debug',
              'src',
              'dapDebugServer.js'
            ),
            '${port}',
            '127.0.0.1', -- nvim-dap has a known issue starting the server if this isn't passed explicitly alongside the port
          },
        },
      }
      -- Same underlying server handles Chrome too, just a different `type` below.
      dap.adapters['pwa-chrome'] = dap.adapters['pwa-node']

      for _, language in ipairs { 'javascript', 'typescript', 'javascriptreact', 'typescriptreact' } do
        dap.configurations[language] = {
          {
            type = 'pwa-node',
            request = 'launch',
            name = 'Launch file',
            program = '${file}',
            cwd = '${workspaceFolder}',
            sourceMaps = true,
            skipFiles = { '<node_internals>/**', '${workspaceFolder}/node_modules/**' },
          },
          {
            type = 'pwa-node',
            request = 'attach',
            name = 'Attach to running Node process',
            processId = require('dap.utils').pick_process,
            cwd = '${workspaceFolder}',
            sourceMaps = true,
          },
          {
            type = 'pwa-chrome',
            request = 'launch',
            name = 'Launch Chrome against localhost',
            url = 'http://localhost:4200', -- Angular's default dev-server port; change per project
            webRoot = '${workspaceFolder}',
            sourceMaps = true,
          },
        }
      end
      ensure_neotest_core()
    end,
  })
end

-- ============================================================
-- SECTION 14: DART / FLUTTER -- flutter-tools.nvim
-- Configures dartls itself (see the note in Section 6's `servers` table --
-- this is why dartls isn't in there anymore). Lazy: loads the first time
-- you open a .dart file.
-- ============================================================
do
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'dart',
    once = true,
    desc = 'Load flutter-tools.nvim',
    callback = function()
      -- Needed for the debugger integration below.
      ensure_dap_core()
      vim.pack.add { gh 'nvim-flutter/flutter-tools.nvim' }
      require('flutter-tools').setup {
        -- No dressing.nvim dependency needed for the device/emulator
        -- picker -- telescope-ui-select.nvim (Section 5) already
        -- overrides vim.ui.select, so it gets used automatically.
        debugger = {
          enabled = true,
          run_via_dap = true, -- routes `:FlutterRun`/`:FlutterDebug` through the same nvim-dap/dapui you already use everywhere else
        },
      }
      -- :FlutterRun, :FlutterDebug, :FlutterDevices, :FlutterEmulators,
      -- :FlutterReload -- the plugin's own commands are short enough that
      -- I didn't wrap them in extra <leader> keymaps; add some yourself
      -- if you end up wanting them.
    end,
  })
end

-- ============================================================
-- SECTION 15: COMPETITIVE PROGRAMMING -- competitest.nvim
-- Purpose-built for this instead of a generic task runner (overseer.nvim,
-- which I floated first) -- it manages testcases as files, compiles, runs
-- your solution against every one of them, and shows pass/fail + diffs in
-- one UI. Works out of the box for C, C++, Rust, Java, Python.
-- Lazy: loads + sets its keymaps the first time you open one of those.
-- ============================================================
do
  vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'c', 'cpp', 'rust', 'python', 'java', 'kotlin' },
    once = true,
    desc = 'Load competitest.nvim',
    callback = function()
      -- Depends on nui.nvim, already installed above for noice.nvim.
      vim.pack.add { gh 'xeluxee/competitest.nvim' }
      require('competitest').setup {
        -- Defaults only add `-Wall`. These match what most online judges
        -- (Codeforces included) compile with, so what passes locally is
        -- more likely to pass there too.
        compile_command = {
          c = {
            exec = 'gcc',
            args = { '-std=c17', '-O2', '-Wall', '-Wextra', '-Wshadow', '$(FNAME)', '-o', '$(FNOEXT)' },
          },
          cpp = {
            exec = 'g++',
            args = { '-std=c++17', '-O2', '-Wall', '-Wextra', '-Wshadow', '$(FNAME)', '-o', '$(FNOEXT)' },
          },
          -- (round 2) Kotlin for competitive programming: kotlinc builds a
          -- self-contained .jar (-include-runtime bundles the Kotlin
          -- Kotlin inside) and java runs it via run_command. Compiles more
          -- slower than C++ -- that is the price of the language, not of this config.
          kotlin = {
            exec = 'kotlinc',
            args = { '-include-runtime', '-d', '$(FNOEXT).jar', '$(FNAME)' },
          },
        },
        run_command = {
          kotlin = { exec = 'java', args = { '-jar', '$(FNOEXT).jar' } },
        },
      }

      vim.keymap.set('n', '<leader>cr', '<cmd>CompetiTest run<cr>', { desc = '[C]ompetiTest [R]un all testcases' })
      vim.keymap.set(
        'n',
        '<leader>cn',
        '<cmd>CompetiTest run_no_compile<cr>',
        { desc = '[C]ompetiTest run without recompiling' }
      )
      vim.keymap.set('n', '<leader>cs', '<cmd>CompetiTest show_ui<cr>', { desc = '[C]ompetiTest re-show last results' })
      vim.keymap.set('n', '<leader>ca', '<cmd>CompetiTest add_testcase<cr>', { desc = '[C]ompetiTest [A]dd testcase' })
      vim.keymap.set(
        'n',
        '<leader>ce',
        '<cmd>CompetiTest edit_testcase<cr>',
        { desc = '[C]ompetiTest [E]dit testcase' }
      )
      vim.keymap.set(
        'n',
        '<leader>cd',
        '<cmd>CompetiTest delete_testcase<cr>',
        { desc = '[C]ompetiTest [D]elete testcase' }
      )
      -- Pulling testcases straight from Codeforces/etc needs the
      -- "Competitive Companion" browser extension talking to `:CompetiTest
      -- receive` -- not set up here since it's a separate browser install,
      -- not an nvim config.
    end,
  })
end

-- ============================================================
-- SECTION 16: RUST EXTRAS -- crates.nvim
-- Lazy: loads the first time you open a Cargo.toml, not on every startup.
-- ============================================================
do
  -- Inline virtual text showing latest/current version next to each
  -- dependency in Cargo.toml, plus actions to upgrade them.
  -- NOTE: crates.nvim only ships completion sources for nvim-cmp/coq.nvim,
  -- not blink.cmp (what you use). Wiring it into the completion menu would
  -- need the extra saghen/blink.compat shim for a single source -- not
  -- worth the added indirection for what's a secondary feature here. You
  -- still get the virtual text and the actions below without it.
  local crates_loaded = false
  vim.api.nvim_create_autocmd('BufRead', {
    pattern = 'Cargo.toml',
    desc = 'Load crates.nvim + buffer-local keymaps',
    callback = function(event)
      if not crates_loaded then
        crates_loaded = true
        vim.pack.add { gh 'saecki/crates.nvim' }
        require('crates').setup {}
      end
      local crates = require 'crates'
      local opts = { buffer = event.buf }
      vim.keymap.set(
        'n',
        '<leader>cu',
        crates.upgrade_crate,
        vim.tbl_extend('force', opts, { desc = 'Crates: [U]pgrade crate under cursor' })
      )
      vim.keymap.set(
        'n',
        '<leader>ck',
        crates.show_popup,
        vim.tbl_extend('force', opts, { desc = 'Crates: Show info popup' })
      )
    end,
  })
end

-- ============================================================
-- SECTION 17: EDITOR EXTRAS -- zen mode, lazygit, sessions, markdown
-- ============================================================
do
  -- Zen mode and the lazygit floating terminal both ship inside snacks.nvim
  -- (already installed in SECTION 4) -- calling them doesn't need a new
  -- plugin or a `zen`/`lazygit` entry in that setup table, same as how
  -- Snacks.explorer() is already called directly elsewhere in this file.
  vim.keymap.set('n', '<leader>tz', function()
    Snacks.zen()
  end, { desc = '[T]oggle [Z]en mode' })
  -- Needs the `lazygit` binary installed separately (not an nvim plugin).
  vim.keymap.set('n', '<leader>gg', function()
    Snacks.lazygit()
  end, { desc = '[G]it: lazy[G]it' })

  -- ==================== Keymaps added in this pass ====================

  -- Close the current buffer WITHOUT breaking the layout: Snacks.bufdelete
  -- respects the windows (it replaces the buffer with an empty one instead
  -- of closing the window). Plain :bd closes whole windows when there are splits.
  vim.keymap.set('n', '<leader>bd', function()
    Snacks.bufdelete()
  end, { desc = '[B]uffer [D]elete (keeps the windows)' })

  -- GitHub permalink of the line (or visual selection) under the cursor:
  -- opens a menu to open it in the browser or copy it to the clipboard.
  -- Zero new plugins: it is another snacks module already present.
  vim.keymap.set({ 'n', 'v' }, '<leader>gy', function()
    Snacks.gitbrowse()
  end, { desc = 'Git: [Y]ank/open GitHub permalink' })

  -- Find and replace across the whole project (VSCode-style UI, over ripgrep):
  -- match preview, search history, and multi-file replacement. Telescope
  -- does not do real replacement -- this gap had been empty forever.
  -- Lazy-loads the first time you press it.
  -- (round 3) now also from VISUAL mode: visualSelectionUsage =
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
  vim.keymap.set({ 'n', 't' }, '<leader>tt', function()
    Snacks.terminal(nil, { win = { position = 'float', width = 0.85, height = 0.85 } })
  end, { desc = '[T]oggle [T]erminal' })

  -- Fullscreen toggle for that same floating terminal. Resizes the window
  -- in place instead of closing/reopening (which would lose scrollback) --
  -- saves whatever float config it had, blows it up to the full screen,
  -- and restores the saved one on the next press. Only works while a
  -- terminal buffer is focused (silently no-ops otherwise).
  do
    local term_saved_win_config = nil
    vim.keymap.set({ 'n', 't' }, '<leader>tF', function()
      local win = vim.api.nvim_get_current_win()
      if vim.bo[vim.api.nvim_win_get_buf(win)].buftype ~= 'terminal' then
        return
      end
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
  vim.keymap.set('n', '<leader>Ss', function()
    require('persistence').load()
  end, { desc = '[S]ession: restore for this dir' })
  vim.keymap.set('n', '<leader>Sl', function()
    require('persistence').load { last = true }
  end, { desc = '[S]ession: restore [L]ast (any dir)' })
  vim.keymap.set('n', '<leader>Sd', function()
    require('persistence').stop()
  end, { desc = "[S]ession: [D]on't save on exit" })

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
    callback = function()
      vim.cmd 'setlocal spell spelllang=en'
    end,
  })
end

-- ============================================================
-- SECTION 18: LINTING -- shellcheck (bash), hadolint (Dockerfile), checkstyle+pmd (Java), golangci-lint+staticcheck (Go), ansible-lint (Ansible)
-- LSP diagnostics already cover a lot of this (clangd, eslint, ts_ls,
-- rust_analyzer+clippy, sonarlint, etc), but these seven were confirmed
-- installed in your real package list and never wired to anything --
-- found on the second, more thorough pass through that list after you
-- asked whether I'd actually been complete about it (I hadn't).
-- ============================================================
do
  vim.api.nvim_create_autocmd('FileType', {
    pattern = {
      'sh', 'dockerfile', 'java', 'go', 'yaml', 'yaml.ansible', 'markdown',
      -- (round 3) filetypes with new linters:
      'lua', 'haskell', 'swift', 'solidity', 'elixir', 'sql', 'kotlin', 'tex',
    },
    once = true,
    desc = 'Load nvim-lint',
    callback = function()
      vim.pack.add { gh 'mfussenegger/nvim-lint' }
      local lint = require 'lint'

      -- (reviewed) markdownlint-cli2: Arch's official [extra] package and
      -- the one you chose (better maintained than npm's markdownlint-cli v1).
      -- nvim-lint's builtin 'markdownlint' linter points at the v1 binary
      -- (`markdownlint --stdin`), so it is fully overridden for cli2: stdin
      -- is passed as `-` (cli2's convention: dash = "glob via stdin") and
      -- problems arrive through stderr as
      -- `stdin:<line> error|warning <rule> <message>` -- format verified
      -- against the real binary (v0.23.2); lines that do not match (the
      -- version banner, "Linting: N files", the summary) fall outside match()
      -- and get ignored. Assigning lint.linters['markdownlint'] directly
      -- would step on nvim-lint's lazy module loading.
      if vim.fn.executable 'markdownlint-cli2' == 1 then
        lint.linters['markdownlint'] = {
          cmd = 'markdownlint-cli2',
          args = { '-' },
          stdin = true,
          ignore_exitcode = true,
          stream = 'stderr',
          parser = function(output, _)
            local diagnostics = {}
            for _, line in ipairs(vim.split(output, '\n')) do
              local lnum, sev, msg = line:match '^stdin:(%d+) (%w+) (.+)$'
              if lnum then
                diagnostics[#diagnostics + 1] = {
                  lnum = tonumber(lnum) - 1,
                  col = 0,
                  severity = sev == 'error' and vim.diagnostic.severity.ERROR or vim.diagnostic.severity.WARN,
                  source = 'markdownlint-cli2',
                  message = msg,
                }
              end
            end
            return diagnostics
          end,
        }
      end
      lint.linters_by_ft = {
        sh = { 'shellcheck' }, -- Neovim's default filetype for both #!/bin/sh and #!/bin/bash scripts
        dockerfile = { 'hadolint' },
        -- Both use their OWN bundled default config out of the box
        -- (checkstyle's built-in Google style, pmd's built-in "quickstart"
        -- ruleset) -- confirmed straight from nvim-lint's source, neither
        -- needed an override. This is on top of jdtls + sonarlint, not a
        -- replacement for either -- three independent opinions on the same
        -- Java code, which is normal (that's exactly what checkstyle/pmd
        -- are FOR: classic, narrower, faster checks that complement a
        -- broader tool like SonarLint rather than duplicate it).
        java = { 'checkstyle', 'pmd' },
        -- golangcilint's actual invoked binary is 'golangci-lint' (hyphenated
        -- -- matches what's in your package list) even though the nvim-lint
        -- linter's own key is 'golangcilint' with no separator.
        go = { 'golangcilint', 'staticcheck' },
        -- Only actually runs on files nvim-ansible (Section 6) tagged
        -- `yaml.ansible` -- listing plain `yaml` here too would try to run
        -- ansible-lint against every random YAML file, most of which
        -- aren't playbooks and would just error.
        ['yaml.ansible'] = { 'ansible-lint' },
        -- (round 2, reviewed) Markdown: markdownlint-cli2 (official [extra];
        -- the 'markdownlint' linter is already overridden above to point
        -- Guard by executable so "command not found" is not spat out on
        -- machines without it -- nvim-lint would raise the warning on every save.
        markdown = vim.fn.executable 'markdownlint-cli2' == 1 and { 'markdownlint' } or nil,
        -- (round 3) The languages that were missing, all guarded by
        -- executable() -- nvim-lint only complains about a listed linter
        -- whose binary does NOT exist; with the guard, machines without
        -- the tool degrade silently, same as markdownlint.
        -- Detailed installs in :CheckExternalDeps (round 3).
        lua = vim.fn.executable 'selene' == 1 and { 'selene' } or nil, -- Lua style (this very file)
        haskell = vim.fn.executable 'hlint' == 1 and { 'hlint' } or nil, -- idiomatic suggestions
        swift = vim.fn.executable 'swiftlint' == 1 and { 'swiftlint' } or nil,
        solidity = vim.fn.executable 'solhint' == 1 and { 'solhint' } or nil,
        -- (round 5 fix) credo installed with `mix archive.install hex credo`
        -- does NOT create its own binary: it runs as `mix credo` -- which is
        -- how nvim-lint invokes it (cmd = 'mix' in the linter's source,
        -- verified). The old executable('credo') guard was ALWAYS false
        -- -> Elixir was left without lint with credo properly installed (your
        -- report). New guard: mix present + archive in ~/.mix/archives
        -- (or an escript in ~/.mix/escripts, also in $PATH now).
        elixir = vim.fn.executable 'mix' == 1
            and (#vim.fn.glob(vim.fn.expand '~' .. '/.mix/archives/credo*', false, true) > 0 or vim.fn.executable 'credo' == 1)
            and { 'credo' }
          or nil, -- inside a mix project
        sql = vim.fn.executable 'sqlfluff' == 1 and { 'sqlfluff' } or nil, -- dialect via .sqlfluff
        kotlin = vim.fn.executable 'ktlint' == 1 and { 'ktlint' } or nil, -- already requested in round 2
        tex = vim.fn.executable 'chktex' == 1 and { 'chktex' } or nil, -- ships with texlive
      }
      vim.api.nvim_create_autocmd({ 'BufWritePost', 'InsertLeave' }, {
        desc = 'Run linters (nvim-lint)',
        callback = function()
          lint.try_lint()
        end,
      })
      lint.try_lint() -- catch the buffer that triggered this load too
    end,
  })
end

-- ============================================================
-- SECTION 19: UNIVERSAL POLISH -- Trouble.nvim + inline color preview
-- Trouble is the one addition here that upgrades every language equally,
-- independent of how developed that language's own LSP/DAP/test story is --
-- it's a nicer UI over vim.diagnostic, which every LSP already feeds
-- regardless of maturity.
-- ============================================================
do
  vim.pack.add { gh 'folke/trouble.nvim' }
  require('trouble').setup {}
  vim.keymap.set(
    'n',
    '<leader>xx',
    '<cmd>Trouble diagnostics toggle<cr>',
    { desc = 'Trouble: Diagnostics (workspace)' }
  )
  vim.keymap.set(
    'n',
    '<leader>xX',
    '<cmd>Trouble diagnostics toggle filter.buf=0<cr>',
    { desc = 'Trouble: Diagnostics (buffer)' }
  )
  vim.keymap.set(
    'n',
    '<leader>xs',
    '<cmd>Trouble symbols toggle focus=false<cr>',
    { desc = 'Trouble: Symbols outline' }
  )
  vim.keymap.set(
    'n',
    '<leader>xl',
    '<cmd>Trouble lsp toggle focus=false win.position=right<cr>',
    { desc = 'Trouble: LSP refs/defs' }
  )
  vim.keymap.set('n', '<leader>xq', '<cmd>Trouble qflist toggle<cr>', { desc = 'Trouble: Quickfix list' })

  -- Inline color swatches for hex/rgb/css-named colors AND Tailwind classes
  -- (bg-red-500, etc) -- relevant given how much Tailwind you write.
  vim.pack.add { gh 'brenoprata10/nvim-highlight-colors' }
  require('nvim-highlight-colors').setup { enable_tailwind = true }
end

-- ============================================================
-- SECTION 20: LUA / NEOVIM DEBUGGING -- one-small-step-for-vimkind (osv)
-- Same nvim-dap infra as everything else above. Specifically useful given
-- how deep you are in Niri/Caelestia/this-very-init.lua work: lets you set
-- breakpoints in your own Neovim config or any installed plugin's Lua and
-- step through it live instead of vim.print()-debugging.
-- ============================================================
do
  local osv_loaded = false
  local function ensure_osv()
    if osv_loaded then
      return
    end
    osv_loaded = true
    ensure_dap_core()
    vim.pack.add { gh 'jbyuki/one-small-step-for-vimkind' }
    local dap = require 'dap'
    dap.adapters.nlua = function(callback, config)
      callback { type = 'server', host = config.host or '127.0.0.1', port = config.port or 8086 }
    end
    dap.configurations.lua = {
      {
        type = 'nlua',
        request = 'attach',
        name = 'Attach to running Neovim instance',
        host = '127.0.0.1',
        port = 8086,
      },
    }
  end

  -- Loads on FileType lua (the common case: editing this config or a
  -- plugin), but <leader>dl also self-loads on first use, so pressing it
  -- from a non-Lua buffer (e.g. wanting to attach to a different running
  -- Neovim instance) still works.
  vim.api.nvim_create_autocmd('FileType', { pattern = 'lua', once = true, callback = ensure_osv })
  -- Run this FIRST (in the Neovim instance/buffer you actually want to
  -- debug) to start the debug server, then <F5> to attach to it.
  vim.keymap.set('n', '<leader>dl', function()
    ensure_osv()
    require('osv').launch { port = 8086 }
  end, { desc = '[D]ebug: [L]aunch osv server (Lua)' })
end

-- ============================================================
-- SECTION 21: SYSTEM DEPENDENCY CHECK -- :CheckExternalDeps
-- Everything above assumes a handful of binaries/libraries that live
-- OUTSIDE Mason's reach -- Mason only manages LSPs/formatters/linters/DAP
-- adapters, never system packages. This doesn't add any new editing
-- capability; it's a single place to verify everything this file has
-- quietly assumed across a very long conversation, instead of you having
-- to hunt back through comments to reconstruct the list.
-- ============================================================
do
  local function check_bin(bin, pkg, why, install_cmd)
    local ok = vim.fn.executable(bin) == 1
    return { ok = ok, name = bin, pkg = pkg, why = why, install_cmd = install_cmd or ('sudo pacman -S ' .. pkg) }
  end

  vim.api.nvim_create_user_command('CheckExternalDeps', function()
    local checks = {
      check_bin('dotnet', 'dotnet-sdk', 'C# via roslyn.nvim'),
      check_bin('cmake', 'cmake', 'CMake projects (cmake-tools.nvim)'),
      check_bin('clang-format', 'clang', 'C/C++ formatting (conform)'),
      check_bin('clang-tidy', 'clang', 'C/C++ linting (clangd --clang-tidy)'),
      check_bin('lazygit', 'lazygit', '<leader>gg'),
      check_bin('tree-sitter', 'tree-sitter-cli (AUR)', 'compiling treesitter parsers'),
      check_bin('node', 'nodejs npm', 'ts_ls/eslint/tailwindcss/prettier/js-debug-adapter'),
      check_bin('python3', 'python', 'jdtls wrapper script, pyright, black/isort/ruff'),
      check_bin('nu', 'nushell', 'nushell LSP (already your shell, just confirming PATH)'),
      check_bin('magick', 'imagemagick', 'snacks.image -- general image conversion (PNG/JPG/etc)'),
      check_bin('gs', 'ghostscript', 'snacks.image -- PDF rendering'),
      check_bin('tectonic', 'tectonic', 'snacks.image -- LaTeX math rendering (lighter than a full texlive install)'),
      -- (round 4/7/8) `bun add -g` instead of `npm install -g`: same npm
      -- registry, faster installer. WHERE the binaries land is decided by
      -- bun according to how bun itself was installed (`bun pm -g bin`
      -- tells you; with the [extra] or AUR/paru bun it is ~/.bun/bin).
      -- pacman does NOT add that dir to the SHELL's PATH (only Section 1
      -- prepends it inside Neovim): if the terminal says "command not found", in NUSHELL (your
      -- shell) add it to $nu.env-path (~/.config/nushell/env.nu):
      --   $env.PATH = ($env.PATH | prepend $"($nu.home-dir)/.bun/bin")
      -- (in bash/zsh: echo 'export PATH="$HOME/.bun/bin:$PATH"' >> ~/.profile).
      -- NOTE: if mmdc complains about not finding Chrome, bun skipped
      -- puppeteer's postinstall that downloads it:
      -- `bunx puppeteer browsers install chrome`, or point at the system's
      -- chromium with: export PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium
      check_bin(
        'mmdc',
        '@mermaid-js/mermaid-cli (bun)',
        'snacks.image -- Mermaid diagram rendering',
        'bun add -g @mermaid-js/mermaid-cli'
      ),
      check_bin('clojure-lsp', 'clojure-lsp-bin', 'Clojure LSP', 'paru -S clojure-lsp-bin'),
      check_bin('elixir-ls', 'elixir-ls', 'Elixir LSP', 'paru -S elixir-ls'),
      check_bin('zls', 'zls', 'Zig LSP -- version must roughly match your zig version'), -- official repo
      check_bin(
        'nimlangserver',
        'nimlangserver',
        'Nim LSP',
        'paru -S nimlangserver-git   # or: nimble install nimlangserver'
      ),
      check_bin('vala-language-server', 'vala-language-server', 'Vala LSP', 'paru -S vala-language-server'),
      check_bin(
        'ocamllsp',
        'ocaml-lsp-server',
        'OCaml LSP',
        'opam install ocaml-lsp-server   # NOT pacman, you already have opam'
      ),
      check_bin(
        'haskell-language-server-wrapper',
        'haskell-language-server-bin',
        'Haskell LSP',
        'paru -S haskell-language-server-bin'
      ),
      -- (round 5 fix) the AUR sonarlint-ls binary is /usr/bin/sonarlint-ls
      -- (the Java launcher); 'sonarlint-language-server' is the official
      -- zip / Mason name. The old check marked x ALWAYS, even with the
      -- package installed -- the dual check lives below, next to credo's.
      -- Java goes separately: the launcher runs the JVM.
      check_bin('java', 'jre-openjdk-headless', 'JVM: sonarlint-ls es java -jar', 'sudo pacman -S jre-openjdk-headless'),
      check_bin('dart', 'dart', 'Dart LSP (flutter-tools.nvim)', 'sudo pacman -S dart'),
      check_bin('flutter', 'flutter', 'Flutter support (flutter-tools.nvim)', 'paru -S flutter'),
      check_bin('checkstyle', 'checkstyle', 'Java linting (nvim-lint)'), -- official repo
      check_bin('pmd', 'pmd', 'Java linting (nvim-lint)'), -- official repo
      check_bin('golangci-lint', 'golangci-lint', 'Go linting (nvim-lint)'), -- official repo
      check_bin('staticcheck', 'staticcheck', 'Go linting (nvim-lint)'), -- official repo
      check_bin('tofu', 'opentofu-bin', 'OpenTofu CLI', 'paru -S opentofu-bin'),
      check_bin('tofu-ls', 'tofu-ls-bin', 'OpenTofu LSP', 'paru -S tofu-ls-bin'),
      -- (round 4/7) pure JS package, no native builds: `bun add -g`
      -- installs it identically to npm. The binary lives in bun's global
      -- bin dir (~/.bun/bin with pacman's bun; `bun pm -g bin` if you
      -- moved it) -- Section 1 prepends it inside Neovim.
      check_bin(
        'ansible-language-server',
        '@ansible/ansible-language-server (bun)',
        'Ansible LSP',
        'bun add -g @ansible/ansible-language-server'
      ),
      check_bin(
        'ansible-lint',
        'ansible-lint ([extra])',
        'Ansible linting (nvim-lint) -- confirmed in official repos',
        'sudo pacman -S ansible-lint'
      ),
      check_bin(
        'asm-lsp',
        'asm-lsp',
        'Assembly LSP -- a Rust crate, not a pacman/AUR package',
        'cargo install asm-lsp'
      ),
      -- ===== Added for the new languages (Sections 6/6B/10/12/13) =====
      check_bin('pwsh', 'powershell', 'PowerShell LSP (powershell_es) + formatting'),
      check_bin('julia', 'julia', 'julials LSP + runic (conform)', 'sudo pacman -S julia'),
      check_bin(
        'sourcekit-lsp',
        'swift-bin (AUR)',
        'Swift LSP (ships with the Swift toolchain)',
        'paru -S swift-bin   # nvim-setup.sh: swiftly (Linux) / Swift.Toolchain (Windows)'
      ),
      -- mojo: `uv tool install mojo` links mojo-lsp-server into
      -- ~/.local/bin, which Section 1 already prepends to $PATH (Arch
      -- does not add it on its own; uv only suggests it).
      -- (win32) the Mojo SDK publishes Linux and macOS wheels only: no
      -- Windows build exists today, so the row reports not-applicable
      -- instead of a failure (WSL2 covers it fully)
      vim.fn.has 'win32' == 1 and {
        ok = true,
        na = true,
        name = 'mojo-lsp-server',
        pkg = 'mojo (uv tool)',
        why = 'Mojo LSP (no Windows SDK build today: use WSL2)',
        install_cmd = 'wsl --install   # then run nvim-setup.sh inside it',
      } or check_bin(
        'mojo-lsp-server',
        'mojo (uv tool)',
        'Mojo LSP + mojo_format + lldb-dap',
        'uv tool install mojo'
      ),
      check_bin(
        'metals',
        'metals (AUR)',
        'Scala/Chisel LSP',
        'paru -S metals'
      ),
      check_bin('ktlint', 'ktlint ([extra])', 'Kotlin formatter (conform)', 'sudo pacman -S ktlint'),
      check_bin('scalafmt', 'scalafmt (AUR)', 'Scala formatter (conform)', 'paru -S scalafmt'),
      check_bin(
        'racket',
        'racket',
        'Racket LSP (racket-langserver)',
        'sudo pacman -S racket   # + raco pkg install racket-langserver'
      ),
      check_bin(
        'swipl',
        'swi-prolog',
        'Prolog LSP (pack lsp_server)',
        'sudo pacman -S swi-prolog   # + swipl -g "pack_install(lsp_server)."'
      ),
      check_bin(
        'elan',
        'elan (AUR)',
        'Lean 4 toolchain (lean.nvim)',
        'paru -S elan-bin   # or lean-lang.org\'s installer'
      ),
      check_bin('latexindent', 'texlive-binextra', 'LaTeX formatter (conform)', 'sudo pacman -S texlive-binextra'),
      check_bin('clingo', 'clingo (PyPI)', 'ASP: solve .lp (:term clingo %)', 'nvim-setup.sh: venv+shim (AUR/uv tool both fail -- no entry points)'),
      check_bin(
        'minizinc',
        'minizinc (AUR)',
        'MiniZinc: :MznRun',
        'paru -S minizinc'
      ),
      check_bin('bqn', 'cbqn (AUR)', 'BQN: run .bqn (:term bqn %)', 'paru -S cbqn'),
      check_bin('verible-verilog-format', 'verible (AUR)', 'SystemVerilog formatter (conform)', 'paru -S verible'),
      check_bin('zig', 'zig', 'Zig: zls + zigfmt + DAP via codelldb', 'sudo pacman -S zig'),
      check_bin(
        'ruff',
        'python-ruff (official)',
        'ruff LSP (live diagnostics) + conform',
        'sudo pacman -S python-ruff   # or: cargo/pip/paru'
      ),
      -- ===== Added in round 2 (runner / competitest / LaTeX / lint) =====
      check_bin('bun', 'bun ([extra])', 'TS/JSX runner + global JS installs (bun add -g)', 'sudo pacman -S bun'),
      check_bin('kotlin', 'kotlin ([extra])', 'Kotlin: runner + competitest (kotlinc included)', 'sudo pacman -S kotlin'),
      check_bin('scala', 'scala (AUR)', 'Scala: runner + REPL', 'paru -S scala'),
      check_bin('swift', 'swift-bin (AUR)', 'Swift: runner + REPL + codelldb', 'paru -S swift-bin   # nvim-setup.sh: swiftly (Linux) / Swift.Toolchain (Windows)'),
      check_bin('java', 'jdk17-openjdk', 'Java: jdtls + single-file runner', 'sudo pacman -S jdk17-openjdk'),
      -- (win32) SumatraPDF is the synctex viewer this config's forward
      -- search uses there; nvim-setup.sh installs it via winget/choco/scoop
      vim.fn.has 'win32' == 1 and check_bin(
        'SumatraPDF',
        'SumatraPDF (winget/choco/scoop)',
        'LaTeX: :TexlabForward (synctex)',
        'nvim-setup.sh installs it automatically'
      ) or check_bin('zathura', 'zathura + zathura-pdf-mupdf', 'LaTeX: :TexlabForward (synctex)', 'sudo pacman -S zathura zathura-pdf-mupdf   # without the PDF plugin it won\'t open .pdf'),
      check_bin(
        'markdownlint-cli2',
        'markdownlint-cli2 ([extra])',
        'Markdown linting (nvim-lint, round 2 revised)',
        'sudo pacman -S markdownlint-cli2'
      ),
      -- ===== Added in round 3 (Section 18 linters) =====
      check_bin('selene', 'selene ([extra])', 'Lua linting (nvim-lint)', 'sudo pacman -S selene'),
      check_bin('hlint', 'hlint ([extra])', 'Haskell linting (nvim-lint)', 'sudo pacman -S hlint'),
      check_bin('swiftlint', 'swiftlint (AUR)', 'Swift linting (nvim-lint)', 'paru -S swiftlint   # nvim-setup.sh: official binaries on every platform'),
      -- (round 4/7) solhint via bun: binary in bun's global bin dir
      -- (~/.bun/bin with pacman; Section 1 prepends it).
      check_bin('solhint', 'solhint (bun)', 'Solidity linting (nvim-lint)', 'bun add -g solhint'),
      check_bin('sqlfluff', 'sqlfluff ([extra])', 'SQL linting (nvim-lint)', 'sudo pacman -S sqlfluff'),
      check_bin(
        'chktex',
        'texlive-binextra',
        'LaTeX linting (nvim-lint, chktex)',
        'sudo pacman -S texlive-binextra   # same package as latexindent'
      ),
    }
    -- gtest isn't a binary, it's a library -- check for the header instead.
    -- Per-OS header locations: /usr/include on Linux, Homebrew's include
    -- dirs on macOS, and on Windows the WinLibs prefix and MSYS2's ucrt64
    -- tree (nvim-setup.sh installs the mingw gtest package into both, so
    -- the compiler finds it through its default search paths).
    local gtest_paths
    if vim.fn.has 'win32' == 1 then
      gtest_paths = {
        vim.fn.expand '~' .. '/.local/share/winlibs/mingw64/include/gtest/gtest.h',
        'C:/msys64/ucrt64/include/gtest/gtest.h',
      }
    elseif vim.fn.has 'mac' == 1 then
      gtest_paths = { '/opt/homebrew/include/gtest/gtest.h', '/usr/local/include/gtest/gtest.h' }
    else
      gtest_paths = { '/usr/include/gtest/gtest.h', '/usr/local/include/gtest/gtest.h' }
    end
    local gtest_ok = false
    for _, gpath in ipairs(gtest_paths) do
      if vim.uv.fs_stat(gpath) ~= nil then
        gtest_ok = true
        break
      end
    end
    table.insert(checks, {
      ok = gtest_ok,
      name = 'gtest',
      pkg = 'gtest',
      why = 'GoogleTest via neotest-ctest',
      install_cmd = 'sudo pacman -S gtest   # nvim-setup.sh: distro package / mingw-w64 gtest on Windows',
    })

    -- (round 5 fix) credo and sonarlint are not simple binary checks:
    -- credo runs as `mix credo` (mix archive = no own binary) and
    -- sonarlint exists as sonarlint-ls (AUR) or sonarlint-language-server
    -- (Mason/official zip). Both check_bin binaries were marked x ALWAYS
    -- even when properly installed (your report).
    table.insert(checks, {
      ok = vim.fn.executable 'mix' == 1
        and (#vim.fn.glob(vim.fn.expand '~' .. '/.mix/archives/credo*', false, true) > 0 or vim.fn.executable 'credo' == 1),
      name = 'credo',
      pkg = 'credo (mix archive)',
      why = 'Elixir linting (nvim-lint)',
      install_cmd = 'mix archive.install hex credo',
    })
    table.insert(checks, {
      ok = vim.fn.executable 'sonarlint-ls' == 1 or vim.fn.executable 'sonarlint-language-server' == 1,
      name = 'sonarlint',
      pkg = 'sonarlint-ls (AUR)',
      why = 'SonarLint multi-language analysis',
      install_cmd = 'paru -S sonarlint-ls',
    })

    local chunks = { { 'External system dependencies (not Mason-managed):\n\n', 'Title' } }
    for _, c in ipairs(checks) do
      local mark = c.ok and (c.na and '· ' or '✓ ') or '✗ '
      local line = string.format('%s%-14s %s', mark, c.name, c.why)
      if not c.ok and not c.na then
        line = line .. '  ->  ' .. c.install_cmd
      end
      table.insert(chunks, { line .. '\n', c.ok and 'DiagnosticOk' or (c.na and 'Comment' or 'DiagnosticError') })
    end
    vim.api.nvim_echo(chunks, true, {})
  end, { desc = 'Check external (non-Mason) binaries/libraries this config assumes' })
end

-- ============================================================
-- SECTION 22: VISUAL WOW -- flash.nvim (jump anywhere) + smear-cursor.nvim
-- ============================================================
do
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
  vim.keymap.set({ 'n', 'x', 'o' }, 's', function()
    require('flash').jump()
  end, { desc = 'Flash' })
  vim.keymap.set({ 'n', 'x', 'o' }, 'S', function()
    require('flash').treesitter()
  end, { desc = 'Flash Treesitter' })
  vim.keymap.set('o', 'r', function()
    require('flash').remote()
  end, { desc = 'Remote Flash' })
  vim.keymap.set({ 'x', 'o' }, 'R', function()
    require('flash').treesitter_search()
  end, { desc = 'Treesitter Search' })
  vim.keymap.set('c', '<C-s>', function()
    require('flash').toggle()
  end, { desc = 'Toggle Flash Search' })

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
end

-- ============================================================
-- SECTION 23: MORE VISUAL WOW -- rainbow-delimiters + sticky context
-- ============================================================
do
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
end

-- ============================================================
-- SECTION 24: PURE FUN -- cellular-automaton.nvim
-- No practical purpose whatsoever, which is the entire point. Turns the
-- current buffer's content into a cellular-automaton animation (rain,
-- Conway's Game of Life). 2k+ stars, well-known in the community for
-- exactly this reason. Ctrl-c stops it if you get bored mid-animation.
-- ============================================================
do
  vim.pack.add { gh 'Eandrju/cellular-automaton.nvim' }
  -- NOT <leader>f -- that's already a standalone keymap (Format buffer,
  -- Section 10), so it can't also be a prefix (same class of bug as the
  -- <leader>q mixup earlier in this conversation).
  vim.keymap.set('n', '<leader>Fl', '<cmd>CellularAutomaton make_it_rain<cr>', { desc = '[F]un: make it rain' })
  vim.keymap.set('n', '<leader>Fg', '<cmd>CellularAutomaton game_of_life<cr>', { desc = '[F]un: game of life' })
end

-- ============================================================
-- SECTION 25: SCROLLBAR -- satellite.nvim
-- Decorated scrollbar on the right edge: diagnostics, git hunks, search
-- matches, and marks all show up as marks on it, so you can see where the
-- errors/changes/matches are in the WHOLE file without scrolling there.
-- gitsigns handler needs gitsigns.nvim, already installed (Section 4).
-- ============================================================
do
  vim.pack.add { gh 'lewis6991/satellite.nvim' }
  require('satellite').setup {
    handlers = {
      search = { enable = true },
      diagnostic = { enable = true },
      gitsigns = { enable = true },
      marks = { enable = true },
    },
  }
end

-- ============================================================
-- SECTION 26: REST CLIENT -- kulala.nvim
-- rest.nvim (the older, more commonly-referenced option) is archived by
-- its own maintainer as of this year -- kulala.nvim is the actively
-- maintained replacement it points people to, not just my own preference.
-- Write requests in a plain .http file, run them, see the response
-- without leaving Neovim -- same idea as Bruno/Insomnium, which you
-- already have as GUI apps.
-- ============================================================
do
  -- .http isn't a filetype Neovim recognizes by default.
  vim.filetype.add { extension = { http = 'http' } }
  vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'http', 'rest' },
    once = true,
    desc = 'Load kulala.nvim',
    callback = function()
      vim.pack.add { gh 'mistweaverco/kulala.nvim' }
      require('kulala').setup {}
      local opts = { buffer = true }
      vim.keymap.set('n', '<leader>Rs', function()
        require('kulala').run()
      end, vim.tbl_extend('force', opts, { desc = '[R]EST: [S]end request' }))
      vim.keymap.set('n', '<leader>Ra', function()
        require('kulala').run_all()
      end, vim.tbl_extend('force', opts, { desc = '[R]EST: send [A]ll in file' }))
      vim.keymap.set('n', '<leader>Rb', function()
        require('kulala').scratchpad()
      end, vim.tbl_extend('force', opts, { desc = '[R]EST: scratchpad' }))
    end,
  })
end

-- ============================================================
-- SECTION 27: RUNNER UNIVERSAL -- <leader>rr / <leader>ri
-- Run the current buffer with the interpreter it deserves, or open a
-- REPL, without typing :!python3 % or memorizing anything. A single
-- RUNNERS table governs the 25+ interpretable filetypes of your list
-- of 37 languages; the compiled ones (C/C++/Rust/Zig/Swift...) have
-- their own path already wired (cmake-tools, competitest, codelldb, :CMakeRun).
--
-- Design:
--   <leader>rr  -- saves the buffer and runs it below (15-line terminal
--                  split, bufhidden=wipe: when the process dies the
--                  window cleans itself up; to keep the output, enter
--                  normal mode with <Esc><Esc> BEFORE it finishes).
--   <leader>ri  -- opens the language's REPL in a terminal (Julia's,
--                  iex, ghci, swipl, racket...).
--   <leader>rl  -- repeats the last launched command (run or REPL).
--   :RunFile / :RunREPL -- same as rr/ri, without the leader.
-- The binary is checked with executable() before launching: if missing,
-- it warns once instead of spitting an ugly terminal error. REPL
-- "file" entrypoints (prolog consults the file) go in repl_file.
-- ============================================================
do
  ---@param bin string binario a comprobar
  ---@return boolean
  local function have(bin)
    return vim.fn.executable(bin) == 1
  end

  -- cmd  = "run this file" command (the path is appended at the end)
  -- repl = the interactive REPL command, as is
  -- repl_file = REPL that accepts the file as an argument (appended at the end)
  -- Each entry notes what installs the binary if it is missing
  -- (it all also shows up in :CheckExternalDeps and :LangSupport).
  local RUNNERS = {
    python = {
      cmd = { 'python3' },
      repl = { 'python3', '-q' }, -- -q: no banner, cleaner
    },
    mojo = {
      -- `mojo file.mojo` compiles-and-runs in one step (JIT); bare `mojo`
      -- opens its REPL. Binary from `uv tool install mojo`.
      cmd = { 'mojo' },
      repl = { 'mojo' },
    },
    lua = {
      cmd = { 'lua' },
      repl = { 'lua' },
    },
    javascript = {
      cmd = { 'node' },
      repl = { 'node' },
    },
    -- Bun runs .ts/.tsx/.jsx directly (no transpilation step), which is
    -- exactly what a runner wants. Without bun, it warns instead of
    -- guessing with node (node does NOT understand TypeScript).
    typescript = {
      cmd = { 'bun' },
    },
    javascriptreact = {
      cmd = { 'bun' },
    },
    typescriptreact = {
      cmd = { 'bun' },
    },
    sh = {
      cmd = { 'bash' },
    },
    nushell = {
      cmd = { 'nu' },
      repl = { 'nu' }, -- your shell: the REPL is nushell itself
    },
    powershell = {
      -- -NoProfile: PS profiles usually print banners/aliases that pollute
      -- the script's output.
      cmd = { 'pwsh', '-NoProfile', '-File' },
      repl = { 'pwsh', '-NoProfile' },
    },
    dart = {
      -- `dart file.dart` runs standalone scripts; for projects with a
      -- with a pubspec.yaml the right way is still :FlutterRun (Section 14).
      cmd = { 'dart' },
      repl = { 'dart' },
    },
    go = {
      -- `go run main.go` (or the current file) compiles to /tmp and runs:
      -- the canonical way to try a standalone main without littering the repo.
      cmd = { 'go', 'run' },
    },
    rust = {
      -- Rust is compiled, but `cargo run` in a toy project is what you
      -- want 90% of the time; for a LOOSE main.rs without a Cargo.toml
      -- there is competitest (<leader>cr), which compiles with plain rustc.
      cmd = { 'cargo', 'run' },
    },
    zig = {
      cmd = { 'zig', 'run' }, -- compiles to zig-cache/ and runs
    },
    nim = {
      -- `nim r file.nim` = in-memory compile & run (official alias of
      -- `nim c -r`). Nim is compiled but this is its scripting flow.
      cmd = { 'nim', 'r' },
      repl = { 'nim', 'secret' }, -- Nim's official REPL
    },
    julia = {
      cmd = { 'julia' },
      repl = { 'julia' },
    },
    elixir = {
      -- .exs (scripts) run directly; .ex is part of a mix project and
      -- running it standalone makes no sense -- that case is `iex -S mix`.
      cmd = { 'elixir' },
      repl = { 'iex' },
    },
    erlang = {
      -- escript is Erlang's standalone-script form (shebang optional).
      cmd = { 'escript' },
      repl = { 'erl' },
    },
    ocaml = {
      -- bare ocaml interprets a top-level; for real day-to-day code it is
      -- dune (dune exec bin/main.exe), but for a loose .ml this works.
      cmd = { 'ocaml' },
      repl = { 'ocaml' },
    },
    haskell = {
      -- runghc interprets without leaving a binary; ghci is the REPL (with
      -- :l file you load the module and play with it). Requires ghc.
      cmd = { 'runghc' },
      repl = { 'ghci' },
    },
    kotlin = {
      -- `kotlin file.kt` (the compiler's script mode) works for loose .kt
      -- and .kts; the real Kotlin DAP is Section 29.
      cmd = { 'kotlin' },
    },
    scala = {
      -- scala 3 runs loose scripts (with or without a shebang). For sbt
      -- projects: `sbt run` (and metals for the LSP).
      cmd = { 'scala' },
      repl = { 'scala' }, -- Scala 3's REPL (formerly Ammonite)
    },
    swift = {
      cmd = { 'swift' }, -- top-level scripts run directly
      repl = { 'swift', 'repl' },
    },
    java = {
      -- Java 11+ runs single-file .java directly with java (JEP 330),
      -- compiling in memory. jdtls's toolchain already covers the rest.
      cmd = { 'java' },
    },
    racket = {
      cmd = { 'racket' },
      repl = { 'racket' }, -- racket a secas = REPL
    },
    prolog = {
      -- `swipl -s file.pl` CONSULTS the file and drops into the top-level:
      -- running and exploring are the same thing in Prolog (that is how it is worked).
      cmd = { 'swipl', '-s' },
      repl = { 'swipl' },
    },
    bqn = {
      -- CBQN (AUR) runs the file and exits. REPL: bare bqn.
      cmd = { 'bqn' },
      repl = { 'bqn' },
    },
    gringo = {
      -- ASP: the natural "runner" is the solver. clingo shows models.
      cmd = { 'clingo' },
    },
    minizinc = {
      -- Just like :MznRun (Section 6B) but through the runner's generic
      -- path: default solver, output to the interactive terminal.
      cmd = { 'minizinc' },
    },
    -- Deliberately WITHOUT an entry (and why):
    --   c/cpp     -> :CMakeRun (Section 9) or competitest (Section 15)
    --   cs        -> projects: `dotnet run` (a single-file runner depends
    --                on .NET 10 file-based apps; too new)
    --   wgsl      -> no standalone runtime: it lives inside a Bevy/wgpu project
    --   solidity  -> forge/hardhat manage the whole cycle
    --   lean      -> `lake build | exec` from the project (lean.nvim helps)
    --   sql       -> depends on the engine and the connection; sqlls already validates
    --   qsharp    -> the QDK decides how to run (dotnet); no safe binary
  }

  -- State for <leader>rl (repeat the last thing launched).
  local last_cmd = nil

  ---Opens a bottom 15-line split, launches `parts` as :terminal and
  ---schedules the cleanup: bufhidden=wipe + TermClose deletes the buffer
  ---(and its window if it is the only one showing it). The robust standard pattern.
  ---@param parts string[] command already assembled, unescaped
  local function open_term(parts)
    local escaped = vim.tbl_map(vim.fn.shellescape, parts)
    vim.cmd 'botright 15split'
    vim.cmd('terminal ' .. table.concat(escaped, ' '))
    local buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].bufhidden = 'wipe'
    vim.api.nvim_create_autocmd('TermClose', {
      buffer = buf,
      once = true,
      desc = 'Runner: clean up finished process buffer',
      callback = function(ev)
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.api.nvim_buf_delete(ev.buf, { force = true })
        end
      end,
    })
    vim.cmd 'startinsert'
  end

  ---Resolves the current buffer's runner. Returns the entry or nil (+warning).
  ---@return table|nil
  local function current_runner()
    local entry = RUNNERS[vim.bo.filetype]
    if not entry then
      vim.notify(
        ('Runner: no entry for "%s" (see Section 27 comments)'):format(vim.bo.filetype),
        vim.log.levels.INFO
      )
      return nil
    end
    return entry
  end

  ---Saves the buffer if modifiable and returns its absolute path.
  ---@return string|nil
  local function save_current_file()
    local file = vim.fn.expand '%:p'
    if file == '' then
      vim.notify('Runner: save the file first', vim.log.levels.WARN)
      return nil
    end
    if vim.bo.modifiable and vim.bo.modified then
      vim.cmd 'silent write'
    end
    return file
  end

  local function run_file()
    local entry = current_runner()
    if not entry then
      return
    end
    if not have(entry.cmd[1]) then
      vim.notify(('Runner: "%s" not in $PATH (see :CheckExternalDeps)'):format(entry.cmd[1]), vim.log.levels.WARN)
      return
    end
    local file = save_current_file()
    if not file then
      return
    end
    local parts = vim.list_extend(vim.deepcopy(entry.cmd), { file })
    last_cmd = parts
    open_term(parts)
  end

  local function run_repl()
    local entry = current_runner()
    if not entry then
      return
    end
    -- Priority: repl_file (REPL + consulted file) > repl > cmd as REPL.
    local parts
    if entry.repl_file then
      local file = save_current_file()
      if not file then
        return
      end
      parts = vim.list_extend(vim.deepcopy(entry.repl_file), { file })
    elseif entry.repl then
      parts = vim.deepcopy(entry.repl)
    else
      vim.notify(('Runner: "%s" has no REPL in Section 27'):format(vim.bo.filetype), vim.log.levels.INFO)
      return
    end
    if not have(parts[1]) then
      vim.notify(('Runner: "%s" not in $PATH (see :CheckExternalDeps)'):format(parts[1]), vim.log.levels.WARN)
      return
    end
    last_cmd = parts
    open_term(parts)
  end

  vim.keymap.set('n', '<leader>rr', run_file, { desc = '[R]un: execute current buffer' })
  vim.keymap.set('n', '<leader>ri', run_repl, { desc = '[R]un: interactive language [R]EPL' })
  vim.keymap.set('n', '<leader>rl', function()
    if last_cmd then
      open_term(last_cmd)
    else
      vim.notify('Runner: nothing launched yet in this session', vim.log.levels.INFO)
    end
  end, { desc = '[R]un: repeat [L]ast execution' })

  vim.api.nvim_create_user_command('RunFile', run_file, { desc = 'Execute the buffer with the Section 27 runner' })
  vim.api.nvim_create_user_command('RunREPL', run_repl, { desc = 'Open the REPL for the buffer language' })
end

-- ============================================================
-- SECTION 28: ADVANCED LATEX -- :TexlabBuild / :TexlabForward
-- The previous round promised in a comment ":LspTexlabBuild (latexmk)"
-- which was never really implemented -- this section delivers on the
-- promise (with other names, because the commands are defined HERE; they
-- do not come from lspconfig or texlab).
--
-- Build: texlab exposes the LSP command textDocument.build, which runs
-- EXACTLY what settings.texlab.build configures (Section 6: tectonic,
-- you already use for snacks.image -- zero new binaries). Output and
-- errors arrive through texlab's notification window.
-- Forward search: textDocument.forwardSearch jumps from the cursor in
-- the .tex to the matching line of the PDF in zathura (synctex). Only
-- active if zathura is installed; without it, the command warns and launches nothing.
--
-- Buffer-local keymaps (only in tex buffers, when texlab is attached):
--   <leader>lb  -- build (:TexlabBuild)
--   <leader>lf  -- forward search (:TexlabForward)
-- ============================================================
do
  ---@return vim.lsp.Client|nil
  local function texlab_client()
    local clients = vim.lsp.get_clients { bufnr = 0, name = 'texlab' }
    return clients[1]
  end

  -- client:exec_command is the modern API (vim.lsp.buf.execute_command
  -- still works but is on its way to deprecation). pcall in case texlab
  -- rejects the command: a clean warning beats a stacktrace.
  vim.api.nvim_create_user_command('TexlabBuild', function()
    local client = texlab_client()
    if not client then
      vim.notify('TexlabBuild: texlab is not attached to this buffer', vim.log.levels.WARN)
      return
    end
    local ok, err = pcall(function()
      client:exec_command {
        title = 'build',
        command = 'textDocument.build',
      }
    end)
    if not ok then
      vim.notify('TexlabBuild failed: ' .. tostring(err), vim.log.levels.ERROR)
    end
  end, { desc = 'LaTeX: build with tectonic via texlab (textDocument.build)' })

  vim.api.nvim_create_user_command('TexlabForward', function()
    local client = texlab_client()
    if not client then
      vim.notify('TexlabForward: texlab is not attached to this buffer', vim.log.levels.WARN)
      return
    end
    local viewer = vim.fn.executable 'zathura' == 1 and 'zathura'
      or ((vim.fn.has 'win32' == 1 and vim.fn.executable 'SumatraPDF' == 1) and 'SumatraPDF' or nil)
    if not viewer then
      vim.notify(
        'TexlabForward: needs a synctex viewer (Linux: zathura, Windows: SumatraPDF -- both installed by nvim-setup.sh)',
        vim.log.levels.WARN
      )
      return
    end
    local ok, err = pcall(function()
      client:exec_command {
        title = 'forwardSearch',
        command = 'textDocument.forwardSearch',
        arguments = { vim.uri_from_bufnr(0), vim.fn.line '.' - 1 }, -- LSP counts from 0
      }
    end)
    if not ok then
      vim.notify('TexlabForward failed: ' .. tostring(err), vim.log.levels.ERROR)
    end
  end, { desc = 'LaTeX: synctex from cursor to the PDF (zathura)' })

  -- Keymaps only for tex buffers; inside the callback the client is
  -- checked so that a .tex without texlab (e.g. a loose template that
  -- does not compile) does not wire keys that only warn.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'tex',
    group = vim.api.nvim_create_augroup('texlab-extras', { clear = true }),
    desc = 'LaTeX keymaps: build and forward search',
    callback = function(event)
      if not texlab_client() then
        return
      end
      local opts = { buffer = event.buf }
      vim.keymap.set('n', '<leader>lb', '<cmd>TexlabBuild<cr>', vim.tbl_extend('force', opts, { desc = 'LaTeX: [B]uild (tectonic via texlab)' }))
      vim.keymap.set('n', '<leader>lf', '<cmd>TexlabForward<cr>', vim.tbl_extend('force', opts, { desc = 'LaTeX: [F]orward search to the PDF' }))
    end,
  })

  -- Context note for the LaTeX side of your config:
  --  - Highlighting: latex + bibtex parsers (Section 12).
  --  - Formatting: latexindent via conform (Section 10).
  --  - Spell-check in .tex: the 'spell-prose' autocmd (Section 17).
  --  - INLINE math rendering in the buffer: snacks.image (Section 4)
  --    -- MATEM math without opening anything.
  --  - Grammar: ltex, English (en-US) (Section 6).
  --  - The "full IDE" step (persistent viewer, continuous builds,
  --    section conceal) is still vimtex, if you ever ask for it.
end

-- ============================================================
-- SECTION 29: DAP EXTRA -- Bash (bashdb), Kotlin, C# (netcoredbg), Swift
-- The previous round left debugging covered for Rust/C/C++/Zig
-- (codelldb), Go (delve), Python (debugpy), Node/Chrome (js-debug), Java
-- (jdtls bundles), Dart (flutter-tools) and Lua (osv). This round completes
-- the picture with the four missing from your list.
--
-- Identical pattern to the Zig block in Section 13: FileType -> once ->
-- ensure_dap_core() (idempotent) + mason-nvim-dap with ITS list of
-- ensure_installed. Calling mason-nvim-dap.setup several times is safe:
-- the install check skips what is already installed and the handlers are
-- the same function -- what it does do is process the union of the lists.
-- ============================================================
do
  -- [[ Bash via bash-debug-adapter ]]
  -- mason-nvim-dap maps the package to a 'bashdb' adapter WITH a complete
  -- configuration included (bashdbdbg/lib paths resolved against Mason's
  -- dir) -- unlike kotlin, nothing is needed by hand here.
  -- Needs 'bashdb' in $PATH (it comes in the bin package (AUR) or with
  -- the repo's bashdb; the adapter itself warns if it cannot find it).
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'sh',
    once = true,
    desc = 'Load the bash-debug-adapter DAP for sh/bash scripts',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
      require('mason-nvim-dap').setup {
        ensure_installed = { 'bash-debug-adapter' },
        automatic_installation = true,
        handlers = {
          function(config)
            require('mason-nvim-dap').default_setup(config)
          end,
        },
      }
    end,
  })

  -- [[ Kotlin via kotlin-debug-adapter ]]
  -- JetBrains' adapter (kotlin-debug-adapter in Mason). Its launch asks
  -- for mainClass and projectRoot; mainClass is asked once per debug
  -- session (MainKt for a top-level main.kt file -- kotlinc generates
  -- that class by convention).
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'kotlin',
    once = true,
    desc = 'Load kotlin-debug-adapter DAP + manual launch config',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
      require('mason-nvim-dap').setup {
        ensure_installed = { 'kotlin-debug-adapter' },
        automatic_installation = true,
        handlers = {
          function(config)
            require('mason-nvim-dap').default_setup(config)
          end,
        },
      }
      -- The configuration is registered by hand too: if mason-nvim-dap
      -- already created one, this overrides it with the version that asks
      -- mainClass (idempotent, no duplicates -- dap.configurations is a
      -- table per filetype; assigning replaces).
      local dap = require 'dap'
      dap.configurations.kotlin = {
        {
          type = 'kotlin',
          request = 'launch',
          name = 'Kotlin: lanzar (pedir mainClass)',
          mainClass = function()
            return vim.fn.input 'mainClass a lanzar (ej. MainKt): '
          end,
          projectRoot = '${workspaceFolder}',
        },
      }
    end,
  })

  -- [[ C# via netcoredbg ]]
  -- netcoredbg (Samsung) speaks vscode-csharp's protocol over .NET:
  -- mason-nvim-dap registers it as the 'coreclr' adapter with configuration
  -- for cs/fs. Requires dotnet-sdk (already in :CheckExternalDeps) and
  -- building before debugging: `dotnet build` (the binary lands in
  -- bin/Debug/...). The manual config below asks for the .dll/.exe path
  -- just like the Zig block asks for the binary -- consistent across sections.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'cs',
    once = true,
    desc = 'Load the netcoredbg DAP for C# (alongside roslyn.nvim)',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
      require('mason-nvim-dap').setup {
        ensure_installed = { 'netcoredbg' },
        automatic_installation = true,
        handlers = {
          function(config)
            require('mason-nvim-dap').default_setup(config)
          end,
        },
      }
      local dap = require 'dap'
      dap.configurations.cs = {
        {
          type = 'coreclr',
          request = 'launch',
          name = 'C#: lanzar (pedir .dll/.exe)',
          program = function()
            return vim.fn.input('Binary path: ', vim.fn.getcwd() .. '/bin/Debug/', 'file')
          end,
          cwd = '${workspaceFolder}',
          stopOnEntry = false,
        },
      }
    end,
  })

  -- [[ Swift via codelldb ]]
  -- sourcekit-lsp (Section 6) is NOT a debug adapter even though it
  -- comes in the same toolchain: debugging Swift is done with LLDB, i.e.
  -- codelldb again (already installed by the Rust/C/C++/Zig block of Section 13).
  -- `swift build` leaves the binary in .build/debug/ with DWARF symbols.
  -- Same as there: F5 and it asks for the path.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'swift',
    once = true,
    desc = 'Load the codelldb DAP for Swift',
    callback = function()
      ensure_dap_core()
      vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
      require('mason-nvim-dap').setup {
        ensure_installed = { 'codelldb' },
        automatic_installation = true,
        handlers = {
          function(config)
            require('mason-nvim-dap').default_setup(config)
          end,
        },
      }
      local dap = require 'dap'
      dap.configurations.swift = {
        {
          type = 'codelldb',
          request = 'launch',
          name = 'Swift: lanzar binario',
          program = function()
            return vim.fn.input('Binary path: ', vim.fn.getcwd() .. '/.build/debug/', 'file')
          end,
          cwd = '${workspaceFolder}',
          stopOnEntry = false,
        },
      }
    end,
  })

  -- Debugging status per language after this section (the 37 of your
  -- list): Rust C C++ Zig Swift (codelldb) / Go (delve) / Python (debugpy)
  -- / JS TS (pwa-node, Chrome via pwa-chrome) / Java (jdtls) / Dart
  -- (flutter-tools) / Bash (bashdb) / Kotlin (kotlin-debug-adapter) /
  -- C# (netcoredbg) / Lua (osv). Without a settled adapter today: Mojo, Lean,
  -- Julia, Haskell, Elixir, OCaml, Nim, Scala (the first four have very
  -- green community DAP stories, too green to wire blindly; Metals can
  -- launch its own DAP if you ever ask for it).
end

-- ============================================================
-- SECTION 30: ROUND 2 UI/UX -- <leader>u toggles, <leader>w windows,
-- path yank <leader>y, extra Telescope pickers and visual indenting
--
-- New groups documented in which-key (Section 4, edited in this
-- round). Everything here is pure keymaps -- zero new plugins, zero
-- startup cost: the UI is already loaded.
-- ============================================================
do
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
  vim.keymap.set('n', '<leader>uC', function()
    require('telescope.builtin').colorscheme { enable_preview = true }
  end, { desc = '[U]i: pick a [C]olorscheme (live preview)' })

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
  vim.keymap.set('n', '<leader>sj', function()
    require('telescope.builtin').jumplist()
  end, { desc = '[S]earch: [J]umplist (jump history)' })
  -- Marks: the m/M/a-z marks of the buffer and file, with preview.
  vim.keymap.set('n', '<leader>sm', function()
    require('telescope.builtin').marks()
  end, { desc = '[S]earch: buffer/file [M]arks' })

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
  -- ]d/[d and ]q/[q are the ones you will use most, with 37 languages
  -- each throwing different diagnostics.
end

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
do
  local diffview_loaded = false
  local function ensure_diffview()
    if diffview_loaded then
      return
    end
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
    if diffview_loaded then
      vim.cmd 'DiffviewClose'
    end
  end, { desc = '[G]it: [Q]uit diffview (restores layout)' })
end

-- ============================================================
-- SECTION 32: :LangSupport -- the map of the 37 languages
-- A single command answers "what support does X have in this config?"
-- without digging through 6000 lines of init.lua or remembering which
-- section it was.
--
--   :LangSupport           -- summary matrix: LSP / TS parser / format /
--                             DAP / test / run, for all 37 -- opens its
--                             own scrollable window (q closes it).
--   :LangSupport rust      -- language card: which server, which binary
--                             to install, how to run, and the gotchas
--                             found along the way (<Tab> completes the
--                             names).
--
-- The data lives in two tables at the top (LANGS and DETAILS): keeping
-- them up to date is editing two lines -- and it is also the config's
-- living documentation. The "✗" marks are honest on purpose: they say
-- "this does not exist TODAY in the ecosystem", not "we didn't wire it".
-- ============================================================
do
  -- Columns: lsp (server name or false), ts (treesitter parser),
  -- fmt (formatter, or 'LSP' if the server itself formats), dap (adapter),
  -- test (how tests run), run (how to execute).
  ---@type table[]
  local LANGS = {
    { 'Rust', 'rust_analyzer', true, 'rustfmt', 'codelldb', 'neotest-rust', 'cargo run / <leader>rr' },
    { 'TypeScript', 'ts_ls + eslint', true, 'prettierd', 'pwa-node', 'neotest-jest/vitest', 'bun / <leader>rr' },
    { 'Python', 'pyright + ruff', true, 'ruff_format', 'debugpy', 'neotest-python', 'python3 / <leader>rr' },
    { 'Dart', 'dartls (flutter-tools)', true, 'LSP', 'flutter (DAP)', 'flutter test', 'dart / <leader>rr' },
    { 'C', 'clangd', true, 'clang-format', 'codelldb', 'neotest-ctest', ':CMakeRun / competitest' },
    { 'C++', 'clangd', true, 'clang-format', 'codelldb', 'neotest-ctest', ':CMakeRun / competitest' },
    { 'C#', 'roslyn.nvim', true, 'LSP', 'netcoredbg', 'dotnet test', 'dotnet run (project)' },
    { 'Go', 'gopls', true, 'LSP', 'delve', 'neotest-golang', 'go run / <leader>rr' },
    { 'SQL', 'sqlls', true, 'sql_formatter', false, false, false },
    { 'NuShell', 'nushell (nu --lsp)', true, 'nufmt', false, false, 'nu / <leader>rr' },
    { 'Bash', 'bashls', true, 'shfmt', 'bashdb', false, 'bash / <leader>rr' },
    { 'PowerShell', 'powershell_es', true, 'LSP', false, 'Pester (external)', 'pwsh / <leader>rr' },
    { 'Solidity', 'solidity_ls_nomicfoundation', true, 'forge_fmt', false, 'forge test', false },
    { 'Elixir', 'elixirls', true, 'LSP', false, 'mix test (external)', 'elixir / iex' },
    { 'OCaml', 'ocamllsp', true, 'LSP', false, 'dune test (external)', 'ocaml / <leader>rr' },
    { 'Assembly', 'asm_lsp', true, false, 'codelldb', false, 'gcc + :CMakeRun' },
    { 'Julia', 'julials', true, 'runic', false, false, 'julia / <leader>rr' },
    { 'Zig', 'zls', true, 'zigfmt', 'codelldb', false, 'zig run / <leader>rr' },
    { 'Mojo', 'mojo-lsp-server', true, 'mojo_format', false, false, 'mojo / <leader>rr' },
    { 'Kotlin', 'kotlin_language_server', true, 'ktlint', 'kotlin-debug-adapter', false, 'kotlin / competitest' },
    { 'Lean', 'lean.nvim (leanls)', true, false, false, false, 'lake build/exec' },
    { 'Haskell', 'hls', true, 'LSP (ormolu)', false, false, 'runghc / ghci' },
    { 'Q#', false, true, false, false, false, 'dotnet + QDK' },
    { 'Swift', 'sourcekit', true, 'LSP', 'codelldb', false, 'swift / <leader>rr' },
    { 'Lua', 'lua_ls', true, 'stylua', 'osv', false, 'lua / <leader>rr' },
    { 'Nim', 'nim_langserver', true, 'LSP', false, false, 'nim r / <leader>rr' },
    { 'SystemVerilog', 'svlangserver', true, 'verible', false, false, 'iverilog (external)' },
    { 'Scala', 'metals', true, 'scalafmt', false, 'sbt test (external)', 'scala / <leader>rr' },
    { 'Chisel', 'metals (via Scala)', true, 'scalafmt', false, 'sbt test (external)', false },
    { 'Racket', 'racket_langserver', true, false, false, 'raco test (external)', 'racket / <leader>rr' },
    { 'MiniZinc', false, false, false, false, false, ':MznRun / <leader>rr' },
    { 'ASP (clingo)', false, false, false, false, false, 'clingo / <leader>rr' },
    { 'HCL', false, true, false, false, false, false },
    { 'WGSL', 'wgsl_analyzer', true, false, false, false, false },
    { 'Prolog', 'prolog_ls', false, false, false, false, 'swipl -s / <leader>ri' },
    { 'BQN', false, true, false, false, false, 'bqn / <leader>rr' },
    { 'LaTeX', 'texlab', true, 'latexindent', false, false, ':TexlabBuild (tectonic)' },
  }

  -- Detail cards (what :LangSupport <name> prints). Real gotchas found
  -- during the improvement rounds -- nothing generic.
  local DETAILS = {
    Rust = 'rust-analyzer runs clippy (not check) on save; crates.nvim adds inline versions in Cargo.toml; DAP via codelldb asking for the binary; cross-compilation: use the project\'s .cargo/config.toml, leave the global config alone.',
    TypeScript = 'ts_ls and denols auto-exclude each other per project (lspconfig changelog); .tsx files need the tsx parser (already installed); Chrome debugging via pwa-chrome pointing at localhost:4200 (Angular); bun runs .ts directly through <leader>rr.',
    Python = 'pyright = types, ruff = lint + imports + format (ruff\'s hover is off so K keeps giving pyright\'s); neotest-python with justMyCode=false to see variables inside pytest; debugpy from Mason via nvim-dap-python.',
    Dart = 'flutter-tools manages ALL of dartls (there is no entry in `servers` on purpose: two dartls = known bug); :FlutterRun/:FlutterDebug go through the same dap-ui as the rest; the dart parser highlights .dart without flutter.',
    ['C'] = 'clangd with --clang-tidy and --background-index; cmake-tools exports compile_commands.json (symlink) which feeds clangd; competitest compiles with -std=c17 -O2 -Wall -Wextra -Wshadow (judge flags).',
    ['C++'] = 'Same as C with -std=c++17; neotest-ctest runs GoogleTest/Catch2/doctest if you register them with gtest_discover_tests() in the CMakeLists.',
    ['C#'] = 'roslyn.nvim (not omnisharp) loads on opening .cs; needs dotnet-sdk; netcoredbg debugs asking for the binary from bin/Debug/ after dotnet build; Mason: roslyn from the Crashdummyy registry.',
    Go = 'gopls + delve were already on your system; nvim-lint adds golangci-lint and staticcheck; neotest-golang hooks <leader>nd to the same delve; go run for a standalone main via the runner.',
    SQL = 'sqlls (MySQL) ONLY attaches if .sqllsrc.json exists at the project root -- without it, total silence (server behavior, not config); conform\'s sql_formatter sorts SELECTs on save.',
    NuShell = 'the .nu filetype had to be declared by hand (Neovim does not ship it); the LSP lives INSIDE the nu binary (not a Mason package); nufmt via pip.',
    Bash = 'bashls + shellcheck (nvim-lint) + shfmt (conform) + bashdb to debug whole scripts with F5 (round 2); #!/bin/sh and #!/bin/bash share the same filetype: sh.',
    PowerShell = 'powershell_es needs pwsh in $PATH (PSES is a PowerShell app); Mason installs the package but the runtime is the system\'s; the server itself formats (PSScriptAnalyzer).',
    Solidity = 'solidity_ls_nomicfoundation: the Hardhat team\'s variant, the maintained one (solidity_ls and solidity are the abandoned ones); forge_fmt formats if you have foundry; official treesitter parser.',
    Elixir = 'elixirls via AUR; the Elixir team is merging ElixirLS/NextLS/Lexical into "Expert" (RC March 2026) -- revisit later; .exs runs standalone, .ex lives inside a mix project; heex highlights Phoenix templates.',
    OCaml = 'ocamllsp installs via opam (not pacman); the binary is called ocamllsp; ocaml_interface highlights .mli; for real projects dune rules (dune exec).',
    Assembly = 'asm_lsp is a Rust crate: cargo install asm-lsp; hover documents EVERY instruction (x86/x86_64/ARM/RISC-V); per-project .asm-lsp.toml picks the gas/nasm flavor; asm + nasm parsers (both dialects).',
    Julia = 'julials takes 30-60s on the FIRST launch (Julia JIT) -- the following ones are normal; Mason: julia-lsp; runic formats (Runic.jl); the <leader>ri REPL is Julia\'s natural workflow.',
    Zig = 'zls and zig must have compatible versions (if it does not attach: zls --version vs zig version); zig-out/bin/ is where codelldb looks for the binary; build.zig.zon uses the zig parser (.zon -> filetype zig).',
    Mojo = 'mojo-lsp-server comes from the `mojo` PyPI package via `uv tool install mojo` (to ~/.local/bin, already in $PATH via Section 1; not Mason); mojo_format runs "mojo format"; parser .so compiled by nvim-setup.sh (:TSInstall mojo does not work); Mojo 1.x removed `fn` (everything is def); Python-style comments (#).',
    Kotlin = 'kotlin_language_server (fwcd) is slow indexing huge Gradle projects the first time -- normal; ktlint formats; kotlin-debug-adapter debugs asking for mainClass (MainKt for main.kt); competitest compiles to .jar with -include-runtime.',
    Lean = 'lean.nvim manages the whole server via elan/lake (lspconfig deliberately ships no Lean 4); each project picks its toolchain with lean-toolchain; infoview with <localleader>i; community parser Julian/tree-sitter-lean.',
    Haskell = 'hls (haskell-language-server) via AUR; formatting via ormolu inside hls itself; runghc runs standalone scripts and ghci is the REPL; GHCup would be the next step if you get serious.',
    ['Q#'] = 'Microsoft does NOT distribute its LSP outside the QDK VS Code extension -- no real LSP today; highlighting via the community parser bezpechno/tree-sitter-qsharp; new QDK v2 syntax: top-level statements (no namespace). Execution: dotnet.',
    Swift = 'sourcekit-lsp comes with the toolchain (AUR: paru -S swift-bin); the server itself formats; debugging with codelldb looking for the binary in .build/debug/ (round 2); top-level scripts run with plain swift.',
    Lua = 'lua_ls with the extended workspace only outside your config; stylua formats (server formatting off); osv debugs THIS init.lua live (<leader>dl starts the server, F5 from another instance); luadoc highlights the ---@ annotations.',
    Nim = 'nim_langserver (lspconfig\'s exact key, underscore included); nim pretty/nimpretty format via the server; nim r compiles-and-runs in memory; nim secret is the REPL.',
    SystemVerilog = 'svlangserver (imc-trading, npm) for better sequences/assertions support than verible-ls; verible-verilog-format formats; gmlarumbe\'s systemverilog parser; iverilog/verilator to compile outside Neovim.',
    Scala = 'metals via AUR (paru -S metals -- NOT Mason; coursier/cs no longer needed); nvim-metals exists if you ever want DAP against sbt suites; scalafmt formats (needs .scalafmt.conf in the project to avoid the defaults); add the metavariables you want.',
    Chisel = 'Chisel IS Scala: Chisel .scala files are plain Scala and Metals understands them through build.sbt (chisel3 as a dependency); the generated FIRRTL does not need to be opened; scalafmt works the same. All Scala support applies automatically.',
    Racket = 'racket_langserver installs FROM racket: raco pkg install racket-langserver (after pacman -S racket); no established formatter; raco test runs the suite outside Neovim; #lang at the top of the file rules.',
    MiniZinc = 'No LSP and no established parser today (honesty first); :MznRun solves the buffer with the default solver and dumps to the quickfix; <leader>rr does the same interactively; comments with %.',
    ['ASP (clingo)'] = 'ASP = Answer Set Programming (clingo/potassco), NOT VBScript\'s ASP; syntax via rkaminsk/vim-syntax-clingo (linked from potassco.org, filetype gringo); solve: <leader>rr or :term clingo %; % comments.',
    HCL = 'Generic HCL (.hcl for Nomad/Consul/Vault): treesitter hcl parser for highlighting; .tf/.tofu go through tofu_ls (OpenTofu) with conform\'s tofu_fmt; there is NO LSP for standalone HCL (hashicorp maintains none) -- highlighting + commentstring is what exists.',
    WGSL = 'wgsl_analyzer (Mason or cargo) for WebGPU/Bevy shaders; no established formatter (naga/wgpu decide the style); the wgsl parser highlights; they live inside a Rust project: the runner is the parent\'s cargo run.',
    Prolog = 'prolog_ls is a SWI-Prolog PACK: swipl -g "pack_install(lsp_server)." Vim\'s built-in syntax for .pl; swipl -s file.pl consults it and drops into the top-level (<leader>ri does exactly that); .lp belongs to clingo (ASP) unless :setf prolog.',
    BQN = 'No LSP today (CBQN ships no server); community parser shnarazk/tree-sitter-bqn; CBQN (AUR) runs with bqn file.bqn; plain bqn for the REPL; # comments; basic snippets in Section 33.',
    LaTeX = 'texlab (Mason) with tectonic build (:TexlabBuild / <leader>lb, you already had it for snacks.image); forward search with zathura (:TexlabForward / <leader>lf); latexindent formats; ltex checks grammar (en-US); inline math rendered by snacks.image.',
  }

  local function cell(v)
    if v == false then
      return '✗'
    elseif v == true then
      return '✓'
    else
      return tostring(v)
    end
  end

  -- (round 10) The matrix gets a real buffer; kept around so running
  -- :LangSupport twice doesn't collide on the buffer name (E937).
  local matrix_buf

  vim.api.nvim_create_user_command('LangSupport', function(opts)
    local arg = opts.args ~= '' and opts.args:lower() or nil

    -- Detail mode: :LangSupport rust  (exact or prefix match -- names with
    -- spaces like "ASP (clingo)" only receive "asp" since the command line
    -- takes a single argument)
    if arg then
      for _, row in ipairs(LANGS) do
        local name = row[1]:lower()
        if name == arg or name:sub(1, #arg) == arg then
          local detail = DETAILS[row[1]] or '(no detail card written yet -- the general matrix says the essentials)'
          local chunks = {
            { ('%s\n'):format(row[1]), 'Title' },
            { ('  LSP:        %s\n'):format(cell(row[2])), 'Normal' },
            { ('  TS parser:  %s\n'):format(cell(row[3])), 'Normal' },
            { ('  Format:     %s\n'):format(cell(row[4])), 'Normal' },
            { ('  DAP:        %s\n'):format(cell(row[5])), 'Normal' },
            { ('  Tests:      %s\n'):format(cell(row[6])), 'Normal' },
            { ('  Run:        %s\n\n'):format(cell(row[7])), 'Normal' },
            { detail .. '\n', 'Comment' },
          }
          vim.api.nvim_echo(chunks, true, {})
          return
        end
      end
      vim.notify('LangSupport: unknown language "' .. opts.args .. '"', vim.log.levels.WARN)
      return
    end

    -- Matrix mode: :LangSupport
    -- (round 10) This matrix used to be nvim_echo'ed to the message area:
    -- 37 rows x ~120 columns NEVER fit there -- noice/cmdline truncate
    -- the middle and :messages history dies on every restart, so the list
    -- looked shorter depending on the day ("the languages were there,
    -- now I don't see them"). A real buffer window (same pattern as
    -- :ConfigHealth) cannot lie: all 37 rows, scrollable, q to close.
    local header = string.format('%-14s %-28s %-4s %-14s %-10s %-18s %s', 'Language', 'LSP', 'TS', 'Format', 'DAP', 'Tests', 'Run')
    local lines = {
      'Per-language support (37) -- :LangSupport <name> for details',
      '',
      header,
    }
    for _, row in ipairs(LANGS) do
      table.insert(lines, string.format(
        '%-14s %-28s %-4s %-14s %-10s %-18s %s',
        row[1],
        cell(row[2]),
        cell(row[3]),
        cell(row[4]),
        cell(row[5]),
        cell(row[6]),
        cell(row[7])
      ))
    end
    table.insert(lines, '')
    table.insert(lines, '✗ = no established support in the ecosystem today (not a config failure).')
    table.insert(lines, 'External binaries: :CheckExternalDeps   -   Run: <leader>rr / <leader>ri')
    table.insert(lines, 'q closes this window')

    -- Re-running must be safe. Creating a buffer whose NAME is already
    -- taken errors (E937), and delete-then-recreate breaks when the
    -- matrix window is the only one left. One persistent scratch buffer,
    -- rewritten in place, sidesteps both.
    if not (matrix_buf and vim.api.nvim_buf_is_valid(matrix_buf)) then
      matrix_buf = vim.api.nvim_create_buf(false, true)
      pcall(vim.api.nvim_buf_set_name, matrix_buf, 'LangSupport')
      vim.bo[matrix_buf].buftype = 'nofile'
    end
    -- Close windows already showing the matrix so it re-opens fresh (when
    -- it is the ONLY window the close fails harmlessly -- pcall -- and the
    -- vsplit below just gives it a sibling instead).
    for _, win in ipairs(vim.fn.win_findbuf(matrix_buf)) do
      pcall(vim.api.nvim_win_close, win, true)
    end
    vim.cmd 'vsplit'
    vim.api.nvim_set_current_buf(matrix_buf)
    vim.bo[matrix_buf].modifiable = true
    vim.api.nvim_buf_set_lines(matrix_buf, 0, -1, false, lines)
    vim.bo[matrix_buf].modifiable = false
    -- The matrix is ~120 cols wide: wrap would turn 37 rows into 80+ and
    -- destroy the columns. One row per language; narrow terminals scroll
    -- sideways (zh/zl) instead.
    vim.wo.wrap = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = matrix_buf, desc = 'Close the LangSupport matrix' })
  end, {
    nargs = '?',
    desc = 'Support matrix for the 37 languages (with per-language detail)',
    complete = function()
      local names = {}
      for _, row in ipairs(LANGS) do
        table.insert(names, row[1]:lower())
      end
      return names
    end,
  })
end

-- ============================================================
-- SECTION 33: OWN SNIPPETS FOR THE RARE LANGUAGES
-- friendly-snippets covers the mainstream languages (Rust, Python, TS,
-- Go, C++...), but has NOTHING for the exotic half of your list:
-- Mojo, WGSL, BQN, MiniZinc, ASP, Q#, Lean, Prolog and Racket. There,
-- every piece of boilerplate you do not hand-write is pure gold -- these
-- snippets cover exactly that: file/element skeletons that in those
-- languages get written dozens of times.
--
-- LuaSnip is already configured (Section 11, luasnip preset); only the
-- per-filetype tables are added. Short prefixes and full-word prefixes
-- for those who prefer expanding after a space (blink's super-tab
-- jumps between placeholders with Tab).
-- ============================================================
do
  local ls = require 'luasnip'
  local s = ls.snippet
  local t = ls.text_node
  local i = ls.insert_node

  -- [[ Mojo ]] (comments like Python; fn/struct with types)
  ls.add_snippets('mojo', {
    s('main', {
      t { 'from sys import argv', '', 'def main():', '    ' },
      i(1, 'print("hello Mojo")'),
      t { '', '', 'if __name__ == "__main__":', '    main()' },
    }),
    s('fn', {
      t 'fn ',
      i(1, 'name'),
      t '(',
      i(2, 'x: Int'),
      t ') -> ',
      i(3, 'None'),
      t { ':', '    ' },
      i(0),
    }),
    s('struct', {
      t { '@value', 'struct ' },
      i(1, 'Name'),
      t { ':', '    ' },
      i(2, 'field: Int'),
      t { '', '' },
      i(0),
    }),
    s('pr', {
      t 'print(',
      i(1, "var"),
      t ')',
    }),
  })

  -- [[ WGSL ]] (vertex/fragment in pairs + uniforms with bindings)
  ls.add_snippets('wgsl', {
    s('vs', {
      t { '@vertex', 'fn vs(' },
      i(1, '@builtin(vertex_index) vi: u32'),
      t { ') -> ' },
      i(2, '@builtin(position) vec4<f32>'),
      t { ' {', '    ' },
      i(0, 'return vec4<f32>(0.0, 0.0, 0.0, 1.0);'),
      t { '', '}' },
    }),
    s('fs', {
      t { '@fragment', 'fn fs(' },
      i(1, 'in: VsOut'),
      t { ') -> ' },
      i(2, '@location(0) vec4<f32>'),
      t { ' {', '    ' },
      i(0, 'return vec4<f32>(1.0, 0.0, 1.0, 1.0);'),
      t { '', '}' },
    }),
    s('struct', {
      t 'struct ',
      i(1, 'Uniforms'),
      t { ' {', '    ' },
      i(2, 'mvp: mat4x4<f32>'),
      t { ',', '};', '' },
      i(0),
    }),
    s('bind', {
      t { '@group(0) @binding(' },
      i(1, '0'),
      t { ') var<uniform> ' },
      i(2, 'uniforms'),
      t ': ',
      i(3, 'Uniforms'),
      t ';',
    }),
  })

  -- [[ BQN ]] (monadic/dyadic blocks + system import)
  ls.add_snippets('bqn', {
    s('fn', {
      t '{ ',
      i(1, '𝕊'),
      t ' ',
      i(2, '𝕩'),
      t { ' ', '' },
      i(0, '  2 × 𝕩'),
      t { '', '}' },
    }),
    s('dyad', {
      t '{ ',
      i(1, '𝕊'),
      t ' ',
      i(2, '𝕨'),
      t ' ',
      i(3, '𝕩'),
      t { ' ', '' },
      i(0, '  𝕨 + 𝕩'),
      t { '', '}' },
    }),
    s('imp', {
      t '•Import "',
      i(1, 'path.bqn'),
      t '"',
    }),
    s('show', {
      t '•Show ',
      i(1, 'val'),
    }),
  })

  -- [[ MiniZinc ]] (full model + pieces)
  ls.add_snippets('minizinc', {
    s('model', {
      t { '% Decision variables', 'var ' },
      i(1, '0..9'),
      t ': ',
      i(2, 'x'),
      t { ';', '', '% Constraints', 'constraint ' },
      i(3, 'true'),
      t { ';', '', '% Objective', 'solve ' },
      i(4, 'satisfy'),
      t { ';', '', 'output ["', '' },
      i(0, 'show(x)'),
      t { '"];' },
    }),
    s('solve', {
      t 'solve ',
      i(1, 'satisfy'),
      t ';',
    }),
    s('constr', {
      t 'constraint ',
      i(1, 'x > 0'),
      t ';',
    }),
    s('pred', {
      t 'predicate ',
      i(1, 'name'),
      t '(',
      i(2, 'x: int'),
      t { ') {', '  ' },
      i(0, 'true'),
      t { '', '}' },
    }),
    s('out', {
      t { 'output ["' },
      i(1, 'solution: \\(x)'),
      t { '"];' },
    }),
  })

  -- [[ ASP / clingo ]] (rule, fact, show, const)
  ls.add_snippets('gringo', {
    s('rule', {
      i(1, 'head'),
      t ' :- ',
      i(2, 'body'),
      t '.',
    }),
    s('fact', {
      i(1, 'fact'),
      t '(',
      i(2, 'arg'),
      t ').',
    }),
    s('show', {
      t '#show ',
      i(1, 'head'),
      t '/',
      i(2, '1'),
      t '.',
    }),
    s('const', {
      t '#const ',
      i(1, 'n'),
      t '=',
      i(2, '10'),
      t '.',
    }),
    s('minim', {
      t '#minimize { ',
      i(1, 'X'),
      t ' : ',
      i(2, 'cond(X)'),
      t ' }.',
    }),
  })

  -- [[ Q# ]] (QDK v2: top-level statements; and the classic wrapper)
  ls.add_snippets('qsharp', {
    s('entry', {
      t { '// QDK v2: top-level statements (no namespace).', '@EntryPoint()', 'operation Main() : Unit {', '    ' },
      i(0, 'Message("hello Q#")'),
      t { '', '}' },
    }),
    s('use', {
      t 'use ',
      i(1, 'q'),
      t ' = Qubit();',
    }),
    s('op', {
      t 'operation ',
      i(1, 'Name'),
      t '(',
      i(2, 'q : Qubit'),
      t ') : ',
      i(3, 'Unit'),
      t { ' {', '    ' },
      i(0),
      t { '', '}' },
    }),
  })

  -- [[ Lean 4 ]] (theorem with proof, example, import)
  ls.add_snippets('lean', {
    s('thm', {
      t 'theorem ',
      i(1, 'name'),
      t ' : ',
      i(2, 'True'),
      t ' := by',
      t { '', '  ' },
      i(0, 'trivial'),
    }),
    s('ex', {
      t 'example : ',
      i(1, 'True'),
      t ' := by',
      t { '', '  ' },
      i(0, 'trivial'),
    }),
    s('imp', {
      t 'import ',
      i(1, 'Mathlib.Tactic'),
    }),
    s('simp', {
      t 'simp [',
      i(1, 'h'),
      t ']',
    }),
  })

  -- [[ Prolog ]] (predicate with clauses, initialization, dynamic)
  ls.add_snippets('prolog', {
    s('main', {
      t { ':- initialization(main).', '', 'main :-', '    ' },
      i(1, 'write("hello"), nl'),
      t { ',', '    halt.' },
    }),
    s('pred', {
      i(1, 'name'),
      t '(',
      i(2, 'X'),
      t { ') :-', '    ' },
      i(0, 'true'),
      t '.',
    }),
    s('dyn', {
      t ':- dynamic ',
      i(1, 'name'),
      t '/',
      i(2, '1'),
      t '.',
    }),
  })

  -- [[ Racket ]] (module, define, lambda, rackunit test)
  ls.add_snippets('racket', {
    s('lang', {
      t { '#lang racket', '', '' },
      i(0, {
        '(define (main)',
        '  (displayln "hello Racket"))',
        '',
        '(main)',
      }),
    }),
    s('def', {
      t '(define (',
      i(1, 'name'),
      t ' ',
      i(2, 'x'),
      t { ')', '  ' },
      i(0),
      t ')',
    }),
    s('lam', {
      t '(lambda (',
      i(1, 'x'),
      t ') ',
      i(2, 'x'),
      t ')',
    }),
    s('test', {
      t '(require rackunit)',
      t { '', '(check-equal? ' },
      i(1, '(f 1)'),
      t ' ',
      i(2, '2'),
      t ')',
    }),
  })
end

-- ============================================================
-- SECTION 33B: LATEX SNIPPETS -- ENGLISH ONLY
-- friendly-snippets ships a generic latex.json (111 assorted utility
-- snippets); here are the environments you actually spend your day in,
-- with labels ready for cleveref (if your preamble does not use
-- cleveref, change \cref to \ref when expanding).
-- Round 14 closed the language story: every snippet in this file is
-- English now (rounds 12-13 had kept five Spanish theorem snippets
-- here; history in the changelog at the bottom). The set is the
-- standard amsthm one (13): thm lemma defn proof eq align cases
-- itemize enumerate fig tab sec cref -- it works for any document with
-- \newtheorem{theorem}... in its preamble. A document that still wants
-- Spanish environments gets them from ITS preamble
-- (\newtheorem{teorema}...), as it always did; copying one of these
-- snippets and renaming the environment is three lines of work.
-- Triggers do not collide with friendly latex.json (it already uses
-- "item": hence itemize/enumerate here).
-- ============================================================
do
  local ls = require 'luasnip'
  local s = ls.snippet
  local t = ls.text_node
  local i = ls.insert_node

  ls.add_snippets('tex', {
    -- [[ ENGLISH SET ]] (standard amsthm names)
    s({ trig = 'thm', dscr = 'theorem with optional name' }, {
      t { '\\begin{theorem}[', '' },
      i(1, 'optional name'),
      t { ']', '  ' },
      i(0),
      t { '', '\\end{theorem}' },
    }),
    s({ trig = 'lemma', dscr = 'lemma' }, {
      t { '\\begin{lemma}', '  ' },
      i(0),
      t { '', '\\end{lemma}' },
    }),
    s({ trig = 'defn', dscr = 'definition' }, {
      t { '\\begin{definition}[', '' },
      i(1, 'Term'),
      t { ']', '  ' },
      i(0),
      t { '', '\\end{definition}' },
    }),
    s({ trig = 'proof', dscr = 'proof' }, {
      t { '\\begin{proof}', '  ' },
      i(0),
      t { '', '\\end{proof}' },
    }),

    -- Display math
    s({ trig = 'eq', dscr = 'equation with label' }, {
      t { '\\begin{equation}', '  ' },
      i(1, 'x = y'),
      t { '', '  \\label{eq:', '' },
      i(2, 'label'),
      t { '}', '\\end{equation}' },
    }),
    s({ trig = 'align', dscr = 'align with label' }, {
      t { '\\begin{align}', '  ' },
      i(1, 'a &= b \\\\'),
      t { '', '  \\label{eq:', '' },
      i(2, 'label'),
      t { '}', '\\end{align}' },
    }),
    s({ trig = 'cases', dscr = 'cases environment' }, {
      t { '\\begin{cases}', '  ' },
      i(1, 'x, & \\text{if } x > 0 \\\\'),
      t { '', '  -x, & \\text{if } x \\le 0', '\\end{cases}' },
    }),

    -- Document structures
    s({ trig = 'itemize', dscr = 'tight itemize' }, {
      t { '\\begin{itemize}[nosep]', '  \\item ' },
      i(0),
      t { '', '\\end{itemize}' },
    }),
    s({ trig = 'enumerate', dscr = 'tight enumerate' }, {
      t { '\\begin{enumerate}[nosep]', '  \\item ' },
      i(0),
      t { '', '\\end{enumerate}' },
    }),
    s({ trig = 'fig', dscr = 'figure with caption and label' }, {
      t { '\\begin{figure}[htbp]', '  \\centering', '  \\includegraphics[width=' },
      i(1, '0.8'),
      t { '\\linewidth]{', '' },
      i(2, 'figures/image'),
      t { '}', '  \\caption{', '' },
      i(3, 'Description'),
      t { '}', '  \\label{fig:', '' },
      i(4, 'label'),
      t { '}', '\\end{figure}' },
    }),
    s({ trig = 'tab', dscr = 'booktabs table with caption and label' }, {
      t { '\\begin{table}[htbp]', '  \\centering', '  \\caption{', '' },
      i(1, 'Description'),
      t { '}', '  \\label{tab:', '' },
      i(2, 'label'),
      t { '}', '  \\begin{tabular}{', '' },
      i(3, 'lll'),
      t { '}', '    \\toprule', '    ' },
      i(4, 'a & b & c \\\\'),
      t { '', '    \\midrule', '    ' },
      i(5, '1 & 2 & 3 \\\\'),
      t { '', '    \\bottomrule', '  \\end{tabular}', '\\end{table}' },
    }),

    -- Writing utilities
    s({ trig = 'sec', dscr = 'section with label' }, {
      t '\\section{',
      i(1, 'Title'),
      t { '}', '\\label{sec:', '' },
      i(2, 'label'),
      t '} ',
    }),
    s({ trig = 'cref', dscr = 'cleveref reference' }, {
      t '\\cref{',
      i(1, 'eq:label'),
      t '}',
    }),
  })
end

-- ============================================================
-- SECTION 34: :Skel -- NEW FILE TEMPLATES
-- Natural companion of the snippets (Section 33): a snippet expands
-- an element INSIDE a file; :Skel writes the COMPLETE skeleton of the
-- newly created file, for languages whose starting boilerplate is fixed.
-- It only acts on EMPTY buffers (in one with content it warns and
-- touches nothing) -- there is no way to step on work by accident.
--
--   :e solution.mzn  ->  :Skel  ->  model var/constraint/solve/output
--   :e kernel.wgsl   ->  :Skel  ->  pair of shaders with a struct
-- ============================================================
do
  local SKELETONS = {
    mojo = [[
from sys import argv


def main():
    print("hello Mojo")


if __name__ == "__main__":
    main()
]],

    wgsl = [[
struct Uniforms {
    mvp: mat4x4<f32>,
    time: f32,
};

@group(0) @binding(0) var<uniform> uniforms: Uniforms;

@vertex
fn vs(@builtin(vertex_index) vi: u32) -> @builtin(position) vec4<f32> {
    let x = f32(vi & 1u);
    let y = f32(vi >> 1u);
    return vec4<f32>(x, y, 0.0, 1.0);
}

@fragment
fn fs() -> @location(0) vec4<f32> {
    return vec4<f32>(1.0, 0.5, 0.8, 1.0);
}
]],

    bqn = [[
# hello BQN: system modules are imported with •Import
sum ← +´

•Show sum 1‿2‿3
]],

    minizinc = [[
% MiniZinc model
var 0..9: x;
var 0..9: y;

constraint x < y;

solve satisfy;

output ["x=", show(x), " y=", show(y)];
]],

    qsharp = [[
// QDK v2: top-level statements (no namespace or wrappers)
@EntryPoint()
operation Main() : Unit {
    use q = Qubit();
    Message("hello Q#");
    Reset(q);
}
]],

    lean = [[
import Mathlib.Tactic

theorem hello (n : Nat) : n + 0 = n := by
  simp
]],

    prolog = [[
:- initialization(main).

main :-
    write('hello Prolog'), nl,
    halt.
]],

    gringo = [[
% Minimal ASP program
p(X) :- q(X), not r(X).

q(1).
q(2).

#show p/1.
]],

    racket = [[
#lang racket

(define (main)
  (displayln "hello Racket"))

(main)
]],

    kotlin = [[
fun main() {
    println("hello Kotlin")
}
]],

    swift = [[
import Foundation

print("hello Swift")
]],

    zig = [[
const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdout = std.io.getStdOut().writer();
    try stdout.print("hello Zig\n", .{});
    _ = allocator; // use the allocator when you need memory
}
]],

    julia = [[
function main()
    println("hello Julia")
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
]],

    python = [[
def main() -> None:
    print("hello Python")


if __name__ == "__main__":
    main()
]],

    go = [[
package main

import "fmt"

func main() {
        fmt.Println("hello Go")
}
]],

    elixir = [[
defmodule Hello do
  def run do
    IO.puts("hello Elixir")
  end
end

Hello.run()
]],

    haskell = [[
main :: IO ()
main = putStrLn "hello Haskell"
]],

    ocaml = [[
let () = print_endline "hello OCaml"
]],

    scala = [[
@main def hello(): Unit =
  println("hello Scala")
]],

    nim = [[
echo "hello Nim"
]],

    rust = [[
fn main() {
    println!("hello Rust");
}
]],
  }

  vim.api.nvim_create_user_command('Skel', function()
    local ft = vim.bo.filetype
    local tpl = SKELETONS[ft]
    if not tpl then
      vim.notify(('Skel: no template for "%s" (available: %s)'):format(ft, table.concat(vim.tbl_keys(SKELETONS), ', ')), vim.log.levels.INFO)
      return
    end
    -- Guard: empty buffers only. line('$') > 1 or a first line with
    -- content means something is written.
    if vim.fn.line '$' > 1 or vim.fn.getline(1) ~= '' then
      vim.notify('Skel: buffer is not empty -- nothing touched', vim.log.levels.WARN)
      return
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(tpl, '\n', { plain = true }))
    vim.cmd 'normal! G' -- cursor at the end of the skeleton
  end, { desc = 'Insert the language template for the buffer (if empty)' })
end

-- ============================================================
-- SECTION 35: FINAL QoL + CONFIG MAINTENANCE
-- Quick LSP panel (<leader>l), inlay hints on by default in Rust, and
-- the auto-maintenance commands: :ConfigStats (how much all this weighs),
-- :ConfigEdit / :ConfigReload, and :PackUpdate.
-- ============================================================
do
  -- ============ <leader>l: panel LSP + LaTeX ============
  -- The real LSP keymaps live in gr* (grd/grr/gri... via the
  -- LspAttach of Section 6); this group is the "server operation"
  -- part: info, restart (for when a server goes zombie -- julials and
  -- kotlin_language_server are the usual suspects) and log.
  vim.keymap.set('n', '<leader>li', '<cmd>LspInfo<cr>', { desc = '[L]SP: [I]nfo on attached servers' })
  vim.keymap.set('n', '<leader>lr', '<cmd>LspRestart<cr>', { desc = '[L]SP: [R]estart the buffer servers' })
  vim.keymap.set('n', '<leader>ll', '<cmd>LspLog<cr>', { desc = '[L]SP: open the [L]og' })
  -- <leader>lb / <leader>lf (LaTeX build/forward) are defined in
  -- Section 28, only in tex buffers.

  -- ============ Inlay hints: ON by default in Rust ============
  -- <leader>th (Section 6) turns them off on the fly. On by default
  -- ONLY for rust_analyzer: its type/parameter hints are the selling
  -- point of rust-analyzer over any IDE, and they take little room.
  -- The other servers stay off (clangd in particular saturates in C++):
  -- if you want another language with hints on, add its client.name to the if.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('inlay-defaults', { clear = true }),
    desc = 'Inlay hints ON by default for rust_analyzer',
    callback = function(event)
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client.name == 'rust_analyzer' then
        vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
      end
    end,
  })

  -- ============ :ConfigStats -- how much all this weighs ============
  vim.api.nvim_create_user_command('ConfigStats', function()
    local ms = (vim.uv.hrtime() - nvim_start_time) / 1e6

    -- vim.pack exposes no listing API; plugins live in
    -- stdpath(data)/site/pack/*/opt/*/ -- directories are counted.
    local pack_base = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'pack')
    local plugin_dirs = vim.fn.glob(vim.fs.joinpath(pack_base, '*', 'opt', '*'), true, true)

    -- Installed parsers (nvim-treesitter is always loaded -- Section 12).
    local parsers = {}
    pcall(function()
      parsers = require('nvim-treesitter').get_installed 'parsers'
    end)

    local clients = vim.lsp.get_clients()

    local chunks = {
      { 'Config status\n\n', 'Title' },
      { string.format('  startup:      %.0f ms\n', ms), ms < 150 and 'DiagnosticOk' or 'DiagnosticWarn' },
      { string.format('  plugins:      %d (vim.pack)\n', #plugin_dirs), 'Normal' },
      { string.format('  TS parsers:  %d installed\n', #parsers), 'Normal' },
      { string.format('  Live LSPs:    %d in this session\n\n', #clients), 'Normal' },
      { '  :LangSupport        matrix of the 37 languages\n', 'Comment' },
      { '  :CheckExternalDeps missing external binaries\n', 'Comment' },
      { '  :lua vim.pack.update()  update plugins\n', 'Comment' },
    }
    vim.api.nvim_echo(chunks, true, {})
  end, { desc = 'Config metrics: startup, plugins, parsers, LSPs' })

  -- ============ :ConfigEdit / :ConfigReload ============
  vim.api.nvim_create_user_command('ConfigEdit', function()
    vim.cmd.edit(vim.fn.stdpath 'config' .. '/init.lua')
  end, { desc = 'Open this init.lua' })

  -- Re-load init.lua WHILE RUNNING. Full honesty: vim.pack.add is
  -- idempotent (re-add = no-op) and augroups with clear=true regenerate
  -- cleanly, BUT autocmds created WITHOUT a group do duplicate (several
  -- FileType in this config). For iterating a small change it is fine;
  -- for anything serious: :ConfigEdit + restart. Not a wrecking ball.
  vim.api.nvim_create_user_command('ConfigReload', function()
    local ok, err = pcall(vim.cmd.source, vim.fn.stdpath 'config' .. '/init.lua')
    if ok then
      vim.notify('init.lua reloaded (caveat: some autocmds get duplicated; restart for serious changes)')
    else
      vim.notify('ConfigReload failed: ' .. tostring(err), vim.log.levels.ERROR)
    end
  end, { desc = 'Hot-reload init.lua (with caveats)' })

  -- ============ :PackUpdate ============
  -- vim.pack.update() already reports what it does on its own; this only
  -- adds an initial notice so you know it started (on slow machines the
  -- download takes a while and without feedback it looks frozen).
  vim.api.nvim_create_user_command('PackUpdate', function()
    vim.notify 'Actualizando plugins (vim.pack.update)...'
    vim.pack.update()
  end, { desc = 'Update every plugin (shortcut for :lua vim.pack.update())' })
end


-- ============================================================
-- SECTION 36: TREESITTER TEXTOBJECTS -- syntax objects and jumps
-- The companion the Section 12 parsers were missing: the 40+ parsers
-- installed already highlight and fold; with textobjects they ALSO answer
-- "select this function" (vam / vim) or "jump to the next class"
-- (]]). And unlike Neovim's builtin ]m (which only works in 4-5
-- filetypes via ftplugin), the treesitter version understands THE 37
-- languages you have parsed -- same muscle,
-- universal coverage.
--
--   am / im   around/inner method or function   (V: whole line)
--   ac / ic   around/inner [c]lass / struct / module
--   aC        around [C]omment (whole block)
--   ]m / [m   start of the next/previous function   (overrides builtin
--             ]m: that one only worked for lua/python)
--   ]M / [M   END of the next/previous function
--   ]] / [[   start of the next/previous class
--   ][ / []   end of the next/previous class
--   ]a / [a   next/previous [a]rgument/parameter
--
-- NOTE on coexistence with mini.ai (Section 4): mini.ai's 'a'/'i'
-- prefixes and these two-letter objects coexist through the same
-- mechanism as always -- Vim waits timeoutlen (300ms) after 'a' to see
-- whether an 'm' follows (this) or it stands alone (mini.ai waits for
-- its object). Normal typing: the longest sequence always wins. Pressing
-- 'a' and waiting 300ms: mini.ai stays waiting for ITS character -- and
-- 'm' would give it an unknown-object error (which does NOT come from
-- this section's mappings).
--
-- The swap module (swap arguments) exists but is deliberately not
-- mapped: there are already three families of ]x/[x and one more would
-- be noise. If you want it: require('nvim-treesitter-textobjects.swap').swap_next
-- '@parameter.inner' to the key you choose.
--
-- The repeatable_move module (; and , to repeat the last jump) is
-- ALSO unmapped: flash.nvim (Section 22) already owns ; and , in its
-- char mode (f/F/t/T with labels) -- wiring them here would break that.
-- flash wins, since it is the one configured first.
-- ============================================================
do
  -- branch main = the version for the nvim-treesitter main that Section
  -- 12 already uses (the old master branch was for the old treesitter module).
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter-textobjects', version = 'main' } }

  require('nvim-treesitter-textobjects').setup {
    select = {
      -- Jump forward if the object is not under the cursor (like
      -- targets.vim): vim from anywhere inside a function's body
      -- selects that function, not only from inside its delimiters.
      lookahead = true,
      -- am/im select the whole function in line mode (V), the
      -- arguments in char mode (v) -- what one expects from each.
      selection_modes = {
        ['@parameter.outer'] = 'v', -- charwise
        ['@function.outer'] = 'V', -- linewise
        ['@class.outer'] = 'V', -- linewise
      },
    },
    move = {
      -- The ]m/]] jumps leave a trace in the jumplist: <C-o> takes you back.
      set_jumps = true,
    },
  }

  local select = require 'nvim-treesitter-textobjects.select'
  local move = require 'nvim-treesitter-textobjects.move'

  ---Helper: text object in visual and operator mode (vam, cim, diam...).
  ---@param keys string
  ---@param capture string textobjects.scm query
  ---@param desc string
  local function sel(keys, capture, desc)
    vim.keymap.set({ 'x', 'o' }, keys, function()
      select.select_textobject(capture, 'textobjects')
    end, { desc = desc })
  end

  ---Helper: jump between objects (normal, visual and operator).
  ---@param keys string
  ---@param fn string name of the move function
  ---@param capture string
  ---@param desc string
  local function mv(keys, fn, capture, desc)
    vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
      move[fn](capture, 'textobjects')
    end, { desc = desc })
  end

  -- Functions: 90% of the use. vam = "visual around method".
  sel('am', '@function.outer', '[A]round [M]ethod/function')
  sel('im', '@function.inner', '[I]nside [M]ethod (without the signature)')
  -- Classes/structs/modules: ac = "around class".
  sel('ac', '@class.outer', '[A]round [C]lass/struct')
  sel('ic', '@class.inner', '[I]nside [C]lass')
  -- Comments: vaC selects the whole comment block. iC is not mapped
  -- because @comment.inner is the "text only" part and is almost never
  -- what one wants with comments.
  sel('aC', '@comment.outer', '[A]round [C]omment (block)')

  -- Jumps between functions (]M = end: useful for "put me at the end of
  -- this function to add a return").
  mv(']m', 'goto_next_start', '@function.outer', 'Next function (start)')
  mv('[m', 'goto_previous_start', '@function.outer', 'Previous function (start)')
  mv(']M', 'goto_next_end', '@function.outer', 'Next function (end)')
  mv('[M', 'goto_previous_end', '@function.outer', 'Previous function (end)')

  -- Jumps between classes. ]] / [[ were classic Vim's "next section"
-- (which guessed with brackets and braces); the treesitter version knows
-- what a real class is, in all 37 languages.
  mv(']]', 'goto_next_start', '@class.outer', 'Next class (start)')
  mv('[[', 'goto_previous_start', '@class.outer', 'Previous class (start)')
  mv('][', 'goto_next_end', '@class.outer', 'Next class (end)')
  mv('[]', 'goto_previous_end', '@class.outer', 'Previous class (end)')

  -- Arguments: navigate the parameter list of a signature or the
  -- arguments of a call without counting commas by hand.
  mv(']a', 'goto_next_start', '@parameter.outer', 'Next argument')
  mv('[a', 'goto_previous_start', '@parameter.outer', 'Previous argument')

  -- Bonus without a keymap: @call.outer (the whole call with arguments)
  -- is available to query by hand when mini.ai does not catch it:
  --   :lua require('nvim-treesitter-textobjects.select').select_textobject('@call.outer', 'textobjects', 'V')
end


-- ============================================================
-- SECTION 37: OIL.NVIM -- the filesystem AS a buffer
-- Section 17 left exactly this pending, and here it is: the snacks
-- explorer (<leader>e) is for LOOKING; oil is for EDITING. A directory
-- opens as a normal buffer where renaming is editing the name, creating
-- a file is adding a line, deleting is dd -- and :w applies EVERYTHING
-- at once (with a confirmation of the changes shown above).
-- Vim-vinegar on steroids, from conform.nvim's author.
--
--   -            opens the parent directory of the current file (vinegar)
--   :Oil       opens any directory
--   :Oil --float    floating version
--   :w         applies the changes (rename/move/create/delete)
--   <CR>       enters the file/directory under the cursor
--
-- '-' overrides the builtin "go up one line" (k already does that).
-- 'nvim .' now opens oil instead of an empty netrw: setup() takes over
-- directory buffers. To go back to netrw: comment out the setup.
-- ============================================================
do
  -- No dependencies (it uses its own render; icons come from
  -- mini.icons with its devicons mock, Section 4).
  vim.pack.add { gh 'stevearc/oil.nvim' }
  require('oil').setup {
    -- view_options already hides what .gitignore ignores by default;
    -- see the hidden with `g?` (oil's in-buffer help, everything comes
    -- with a toggle) or by setting show_hidden = true.
    view_options = {
      show_hidden = false,
    },
    -- Confirmation window on :w with the detected moves: by default it
    -- asks only when something is ambiguous (a rename detected as
    -- delete+create). This is the part that avoids disasters.
    skip_confirm_for_simple_edits = false,
  }

  vim.keymap.set('n', '-', '<cmd>Oil<cr>', { desc = 'oil: open parent directory' })

  -- Deliberate coexistence with the snacks explorer: <leader>e (Section
  -- 5) remains the tree for orientation; '-' is the quick editor for
  -- names/paths. Two different tools, zero conflict.
end


-- ============================================================
-- SECTION 38: HARPOON -- the 4-6 files you REALLY work on
-- The problem it solves is not "finding files" (telescope does that):
-- it is the LOOP. With 37 languages and several projects, you spend
-- the day bouncing between the same 4 files (main.rs, mod.rs, test.rs,
-- README) and <leader><leader> + typing the name every time is friction
-- adding up. Harpoon marks them and gives them direct keys.
--
--   <leader>aa   adds the current file to the list
--   <leader>am   marked-files menu (reorder with the menu's keys,
--                 delete with dd, save and jump with <CR>)
--   <leader>a1-4  jumps straight to file 1..4
--   <leader>ap / <leader>an   previous / next marked file
--
-- The menu uses harpoon's own UI (fast, no dependencies) and not the
-- telescope extension: the one in the README is example code to assemble
-- by hand (~30 lines) and adds nothing here.
-- ============================================================
do
  -- IMPORTANT: branch harpoon2 -- this file's API is v2's
  -- (harpoon:list()/harpoon:ui:...). The master branch is the old v1
  -- with an incompatible API (harpoon.term, mark.add_file...).
  vim.pack.add { { src = gh 'ThePrimeagen/harpoon', version = 'harpoon2' } }

  local harpoon = require 'harpoon'
  harpoon:setup()

  vim.keymap.set('n', '<leader>aa', function()
    harpoon:list():add()
  end, { desc = '[A]dd file to [A]rpoon' })

  vim.keymap.set('n', '<leader>am', function()
    harpoon.ui:toggle_quick_menu(harpoon:list())
  end, { desc = '[A]rpoon: [M]enu of marked files' })

  -- Direct 1-4: harpoon's reason to exist. With leader (not the README's
  -- <C-e>) so it does not step on the one-line scroll of <C-e>.
  for i = 1, 4 do
    vim.keymap.set('n', string.format('<leader>a%d', i), function()
      harpoon:list():select(i)
    end, { desc = ('[A]rpoon: jump to marked file %d'):format(i) })
  end

  vim.keymap.set('n', '<leader>an', function()
    harpoon:list():next()
  end, { desc = '[A]rpoon: next marked file' })

  vim.keymap.set('n', '<leader>ap', function()
    harpoon:list():prev()
  end, { desc = '[A]rpoon: previous marked file' })

  -- The list is per project (the .git/workspace root) automatically:
  -- there is nothing to configure for the robot to have its marked files
-- and CheatHub its own. It persists across sessions in stdpath(data).
end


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
do
  vim.pack.add { gh 'gbprod/yanky.nvim' }
  require('yanky').setup {
    -- defaults: 100 entries, storage = shada (zero dependencies),
    -- syncs with the numbered registers "1-"9 (which keep existing as
    -- always for "2p etc).
    ring = { history_length = 100, storage = 'shada' },
    -- [ROUND 16] sync_with_ring is OFF. It registers FocusGained/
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
  vim.keymap.set('n', '<leader>sp', function()
    require('telescope').extensions.yank_history.yank_history()
  end, { desc = '[S]earch [P]aste history (yanky)' })
end


-- ============================================================
-- SECTION 40: QUICKER.NVIM + TODO jumps -- the two workhorses of the quickfix
-- Your quickfix gets EVERYTHING: :grep (Section 1), :MznRun (Section 6B),
-- checkstyle/pmd, golangci-lint, markdownlint (Section 18), :TodoQuickFix
-- (below)... and the native one is a flat file:line list with no
-- highlighting and no editing. quicker turns it into something worthy:
-- syntax-highlighted preview, expandable context per entry, and list editing.
--
--   > (in qf)   expands 2 lines of context around each entry
--   < (in qf)   collapses the context
--   (also:      edit the qf list as a buffer and save = reorder
--               entries; see :h quicker)
--
-- And the TODOs: todo-comments (Section 4) highlighted them but did not
-- let you JUMP between them or list them. Now:
--
--   ]t / [t       next/previous TODO/FIXME/WARNING/HACK comment
--   <leader>st    all the project's TODOs in telescope
--   <leader>sT    same in Trouble (grouped by type)
--   :TodoQuickFix / :TodoLocList -- to whichever list you prefer
--
-- NOTE: ]t/[t override Neovim 0.11's builtin "next/previous TAB"
-- (Section 30's note announced it as "you don't use tabs"). The trade
-- is confirmed: jumping TODOs daily > jumping tabs you never use.
-- ============================================================
do
  -- [[ quicker.nvim: lazy on the first quickfix that opens ]]
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'qf',
    once = true,
    desc = 'Load quicker.nvim',
    callback = function()
      vim.pack.add { gh 'stevearc/quicker.nvim' }
      -- It comes well equipped by default: treesitter+LSP highlighting
      -- of each line, headers separating by file, list editing as a
      -- normal buffer, and sane opts (no relative numbers, no wrap).
      -- Only the two context keys are added.
      require('quicker').setup {
        keys = {
          {
            '>',
            function()
              require('quicker').expand { before = 2, after = 2, add_to_existing = true }
            end,
            desc = 'quicker: expand context',
          },
          {
            '<',
            function()
              require('quicker').collapse()
            end,
            desc = 'quicker: collapse context',
          },
        },
      }
    end,
  })

  -- [[ TODO jumps and lists (todo-comments already loaded in Section 4) ]]
  vim.keymap.set('n', ']t', function()
    require('todo-comments').jump_next()
  end, { desc = 'Next TODO (TODO/FIXME/HACK/WARNING)' })

  vim.keymap.set('n', '[t', function()
    require('todo-comments').jump_prev()
  end, { desc = 'Previous TODO' })

  vim.keymap.set('n', '<leader>st', '<cmd>TodoTelescope<cr>', { desc = '[S]earch project [T]ODOs' })

  vim.keymap.set('n', '<leader>sT', '<cmd>TodoTrouble<cr>', { desc = '[S]earch TODOs in Trouble (by type)' })

  -- Useful variants without a keymap: :TodoTelescope keywords=TODO,FIX
  -- filters by exact word; :TodoQuickFix sends them to the qf list
  -- (which just now looks good with quicker).
end


-- ============================================================
-- SECTION 41: LIGHTBULB (visible code actions) + TS-AUTOTAG
-- Two minor gaps that add up:
--   1) gra (code action, Section 6) only "shines" when you ALREADY know
--      there is an action. Lightbulb's bulb TELLS you: a sign in the
--      signcolumn whenever the cursor rests on a line with available
--      actions (fix, refactor, quickfix). With 37 languages and servers
--      of uneven maturity, the passive notice is what makes them get USED.
--      what makes them get USED.
--   2) In html/tsx/vue/svelte/heex, renaming a tag by hand means
--      editing two places (opening and closing). ts-autotag keeps the
--      pair in sync when editing either one, and closes the tag when
--      you type '</'. You notice it every minute with Angular and
--      Phoenix templates.
-- ============================================================
do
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
end


-- ============================================================
-- SECTION 42: INTERACTIVE SQL -- vim-dadbod + dadbod-ui
-- SQL was the only language in your list that was "look only": sqlls
-- syntax and sql_formatter tidies it (Sections 6/10), but RUNNING meant
-- a terminal. dadbod runs the buffer's query against the database
-- and shows the result in its own tab; dadbod-ui, as you saw:
-- connection drawer, inline editing of results, history.
--
--   :DBUI          open the interface (left drawer)
--   :DBUIToggle    show/hide
--   In a query buffer: WRITING the file (:w) RUNS it.
--   <Plug>(DBUI_JumpToForeignKey) jumps from a result to its parent
--   row (mapped by default in the results).
--
-- Connections (any of the three):
--   1. :DBUIAddConnection   -- typed, stays saved (save_connection)
--   2. g:dbs                -- in this file, e.g.
--        vim.g.dbs = { dev = 'mysql://user:pass@localhost:3306/robot' }
--   3. $DBUI_URL / $DATABASE_URL in the project's environment
-- The adapter uses the engine's CLI CLIENT: mysql/mariadb, psql, sqlite3
-- -- whichever binary you have (CheckExternalDeps warns below).
-- ============================================================
do
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'sql',
    once = true,
    desc = 'Load vim-dadbod + dadbod-ui',
    callback = function()
      -- The drawer's icons come from nerd fonts (this config already
      -- assumes you have them, Section 1); with 1 it uses them, with 0
      vim.g.db_ui_use_nerd_fonts = vim.g.have_nerd_font and 1 or 0
      -- Saves the connections added with :DBUIAddConnection so you do
      -- not re-type them every session (they live in stdpath(data),
      -- outside the repo -- credentials NEVER inside init.lua).
      vim.g.db_ui_save_connection = 1
      vim.pack.add { gh 'tpope/vim-dadbod', gh 'kristijanhusak/vim-dadbod-ui' }
      -- No setup() to call: dadbod-ui activates through its commands
      -- (:DBUI and family) using the g: above. Zero keymaps: the
      -- commands are short and the UI brings its own inside.
    end,
  })
end


-- ============================================================
-- SECTION 43: ROUND 3 QoL -- sane indents, missing pickers,
-- :Rename, closing other buffers and neotest-to-the-failure
-- Deliberately jumbled: everything here is 5-25 line pieces that do
-- not deserve their own section, but together you notice them daily.
-- ============================================================
do
  -- ============ Default indenting for NEW files ============
  -- kickstart never pinned a global shiftwidth, and Vim's default is 8:
  -- a new file in a filetype without treesitter-indent was born with
  -- 8-column indents. guess-indent (Section 4) corrects when OPENING
  -- existing files (reading their real indentation); these values cover
  -- the "freshly created file" case until your own decides otherwise
  -- (and the project's editorconfig overrides both, if present).
  vim.o.expandtab = true
  vim.o.shiftwidth = 4
  vim.o.tabstop = 4
  -- Cap the completion menu height at 10 lines: without this a noisy
  -- source (blink's buffer source in large files) can eat half the
  -- screen. 10 is the de facto standard of IDEs.
  vim.o.pumheight = 10

  -- Per-filetype exceptions guess-indent CANNOT guess (an empty
  -- Makefile "has" no indentation to read, but it truly REQUIRES tabs;
  -- your CI/Ansible/Helm YAML uses 2 by convention).
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('lang-opts', { clear = true }),
    desc = 'Per-language local options (indent exceptions)',
    callback = function(ev)
      -- ev.match brings the filetype exactly as it fires ('yaml.ansible'
      -- arrives COMPOUND, not as 'yaml' -- the whole family must be handled).
      local ft = ev.match
      local two = { yaml = true, json = true, terraform = true, hcl = true, helm = true }
      if two[ft] or ft:sub(1, 5) == 'yaml.' then
        vim.bo[ev.buf].shiftwidth = 2
        vim.bo[ev.buf].tabstop = 2
        vim.bo[ev.buf].softtabstop = 2
      elseif ev.match == 'make' then
        vim.bo[ev.buf].expandtab = false -- Make exige TABs literales
      end
    end,
  })

  -- No automatic comment-leader when pressing o/O: 'formatoptions' comes
  -- with 'o' enabled, mid-code typing inserts a '// ' that has to be
  -- deleted. 'r' is kept (leader on Enter inside a comment), which IS
  -- what one expects when writing multi-line comments.
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('no-auto-comment-o', { clear = true }),
    desc = 'Remove the auto comment-leader on o/O',
    callback = function()
      vim.opt_local.formatoptions:remove 'o'
    end,
  })

  -- ============ <leader>bo: close the OTHER buffers ============
  -- <leader>bd's brother (Section 17): closes everything EXCEPT the
  -- current one, respecting windows just like it (Snacks.bufdelete with
  -- filter -- API verified against its source in round 1).
  vim.keymap.set('n', '<leader>bo', function()
    local current = vim.api.nvim_get_current_buf()
    Snacks.bufdelete {
      filter = function(b)
        return b ~= current
      end,
    }
  end, { desc = '[B]uffer: close the [O]thers (keep only this one)' })

  -- ============ Centered searches ============
  -- n/N leave the match centered on screen (zz) without touching the
  -- jumplist's content (zzv also preserves the column). If you prefer
  -- the dry jump: delete these two lines.
  vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search match (centered)' })
  vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous search match (centered)' })

  -- ============ neotest: jump to the failure ============
  -- The full TDD loop without touching the summary: run <leader>nr,
  -- and with <leader>nj you land DIRECTLY on the next failing test's
  -- line (with the output floating in <leader>no if you want to see it).
  vim.keymap.set('n', '<leader>nj', function()
    require('neotest').jump.next { status = 'failed' }
  end, { desc = '[N]eotest: jump to the next failed test' })
  vim.keymap.set('n', '<leader>nk', function()
    require('neotest').jump.prev { status = 'failed' }
  end, { desc = '[N]eotest: jump to the previous failed test' })
  -- (they need neotest loaded: if pressed before opening a testable
  -- file, the require fails cleanly with an nvim message -- not pretty
  -- but harmless; :h neotest.jump for the options)

  -- ============ :Rename -- rename the current file ============
  -- The classic "save as" flow Neovim never shipped: it renames the
  -- file on disk, reopens the new buffer and drops the old one from the
  -- listing. Optional argument: ':Rename main2.rs' (relative to the same
  -- directory); without an argument it asks, pre-filled with the current name.
  vim.api.nvim_create_user_command('Rename', function(opts)
    local old = vim.api.nvim_buf_get_name(0)
    if old == '' then
      vim.notify('Rename: buffer has no file on disk yet', vim.log.levels.WARN)
      return
    end
    local dir = vim.fn.fnamemodify(old, ':h')
    local name = opts.args ~= '' and opts.args or vim.fn.input('New name: ', vim.fn.fnamemodify(old, ':t'))
    if name == '' or name == vim.fn.fnamemodify(old, ':t') then
      return
    end
    local target = vim.fs.joinpath(dir, name)
    local ok, err = pcall(vim.fn.rename, old, target)
    if not ok then
      vim.notify('Rename failed: ' .. tostring(err), vim.log.levels.ERROR)
      return
    end
    local oldbuf = vim.api.nvim_get_current_buf()
    vim.cmd.edit(target)
    if vim.api.nvim_buf_is_valid(oldbuf) then
      vim.api.nvim_buf_delete(oldbuf, { force = true })
    end
  end, { nargs = '?', complete = 'file', desc = 'Rename the buffer file (and the buffer)' })

  -- ============ Telescope pickers that were missing ============
  local builtin = require 'telescope.builtin'
  -- The ": " register with all its content visible BEFORE pasting.
  vim.keymap.set('n', '<leader>s"', builtin.registers, { desc = '[S]earch [R]egisters ("0-"9, a-z, +)' })
  -- The command-line history with : in command mode
  -- (recover that command from 20 steps ago without pressing up).
  vim.keymap.set('n', '<leader>s:', builtin.command_history, { desc = '[S]earch [:] command history' })
  -- Same for the search history.
  vim.keymap.set('n', '<leader>s;', builtin.search_history, { desc = '[S]earch [/] search history' })
  -- Man pages: C/CLI documentation (sqlite3, docker, gcc) without leaving.
  vim.keymap.set('n', '<leader>sM', builtin.man_pages, { desc = '[S]earch [M]an pages' })

  -- [[ telescope-undo.nvim: the undo tree, navigable ]]
  -- undofile (Section 1) already keeps infinite history; this picker
  -- makes it VISIBLE: every file state on a timeline with the diff of
  -- each change, and <CR> travels to that state. For "what did I touch
  -- 20 minutes ago" without g-? archaeology.
  vim.pack.add { gh 'debugloop/telescope-undo.nvim' }
  pcall(require('telescope').load_extension, 'undo')
  vim.keymap.set('n', '<leader>su', function()
    require('telescope').extensions.undo.undo()
  end, { desc = '[S]earch [U]ndo history (with diffs)' })
end


-- ============================================================
-- SECTION 44: COLORSCHEMES ALTERNATIVOS -- tokyonight, catppuccin, kanagawa
-- Dracula remains the default theme (Section 4); these three are the
-- quality "change of clothes" for <leader>uC, which already does a live
-- preview while you move through the list (Section 30). Zero setup()
-- -- with no configuration they use their defaults, which are exactly
-- the ones everybody uses; and zero startup cost: an unloaded colorscheme
-- is just one more file on disk until :colorscheme asks for it.
--
--   tokyonight     folke's "deep blue" -- the default variant;
--                  -storm/-moon/-day/-night via <leader>uC
--   catppuccin     soft pastel; -mocha/-macchiato/-frappe/-latte
--   kanagawa       Japanese "sumi-e"; -wave/-dragon
--
-- To make one of these the real DEFAULT: change the
-- vim.cmd.colorscheme 'dracula' line of Section 4 (and lualine's theme
-- 'dracula-nvim' for the corresponding one -- lualine ships all three
-- preparados: 'tokyonight', 'catppuccin', 'kanagawa').
-- (termguicolors is on by default since Neovim 0.10 -- nothing to touch.)
-- nothing to touch.)
-- ============================================================
do
  vim.pack.add {
    gh 'folke/tokyonight.nvim',
    gh 'catppuccin/nvim',
    gh 'rebelot/kanagawa.nvim',
  }
end


-- ============================================================
-- SECTION 45: :ConfigHealth -- the full checkup of the whole config
-- :CheckExternalDeps (Section 21) looks at binaries; :ConfigStats (35) gives
-- metrics. This is the third one and it looks at whether the WHOLE
-- building is healthy: the versions of the runtimes that feed Mason,
-- the clipboard, parsers, LSPs defined-vs-attached, installed plugins
-- and the file itself. The result lands in a buffer with the
-- 'checkhealth' filetype -- the SAME highlighting used by native
-- :checkhealth (green OK, red ERROR), without inventing anything new.
--
--   :ConfigHealth   -- opens the report in a vertical split
-- ============================================================
do
  ---Runs `bin --version` (or a custom cmd) and returns the first line.
  ---@param bin string
  ---@param arg? string
  ---@return string
  local function bin_version(bin, arg)
    local res = vim
      .system({ bin, arg or '--version' }, { text = true })
      :wait()
    local out = (res.code == 0 and (res.stdout or '') or ''):gsub('[\r\n].*$', '')
    return out ~= '' and out or '(no output)'
  end

  ---Report line. ok=true/false/nil(warning).
  ---@param lines string[]
  ---@param label string
  ---@param value string
  ---@param ok boolean|nil
  local function report(lines, label, value, ok)
    local mark = ' - **OK**      '
    if ok == false then
      mark = ' - **ERROR**   '
    elseif ok == nil then
      mark = ' - **NOTA**    '
    end
    table.insert(lines, ('%s%-22s %s'):format(mark, label, value))
  end

  vim.api.nvim_create_user_command('ConfigHealth', function()
    local lines = {}

    -- ===== Neovim =====
    table.insert(lines, '## Neovim')
    local ver = vim.version()
    local nvim_ok = ver.major == 0 and ver.minor >= 12 or ver.major > 0
    report(lines, 'version:', tostring(ver), nvim_ok and true or false)
    if not nvim_ok then
      table.insert(lines, '   vim.pack (this config\'s package manager) requires 0.12+')
    end
    report(
      lines,
      'clipboard:',
      vim.o.clipboard == 'unnamedplus' and 'unnamedplus (OS sync active, Section 1)' or vim.o.clipboard,
      vim.o.clipboard == 'unnamedplus' and true or nil
    )
    local cb = vim.g.clipboard
    report(
      lines,
      'clipboard provider:',
      type(cb) == 'table' and cb.name or '(Nvim auto-detect)',
      nil
    )
    report(
      lines,
      'clipboard focus-sync (yanky):',
      'off -- a hung clipboard cannot freeze focus switches (round 16)',
      nil
    )
    report(lines, 'persistent undo:', vim.o.undofile and 'on' or 'OFF', vim.o.undofile)

    -- ===== External runtimes (the ones Mason needs underneath) =====
    table.insert(lines, '')
    table.insert(lines, '## External runtimes')
    -- node feeds half of Mason's LSPs (ts_ls, eslint, html,
    -- cssls, angularls, svlangserver...); python3, jdtls's wrapper.
    for _, bin in ipairs { 'node', 'python3', 'git', 'rg', 'make' } do
      if vim.fn.executable(bin) == 1 then
        report(lines, bin .. ':', bin_version(bin), true)
      else
        report(lines, bin .. ':', 'not found', false)
      end
    end
    if vim.fn.executable 'node' == 0 then
      table.insert(lines, '   without node, ~10 Mason LSPs won\'t start (see :CheckExternalDeps)')
    end
    -- Optional tools (they block nothing): an informative report
    -- of the ones feeding specific features of this config.
    local optional = {
      { 'lazygit', '<leader>gg (Section 17)' },
      { 'zathura', ':TexlabForward (Section 28)' },
      { 'tectonic', ':TexlabBuild + snacks.image math' },
      { 'magick', 'snacks.image -- images' },
      { 'sqlite3', ':DBUI against sqlite databases' },
      { 'tree-sitter', 'community parsers (Section 12)' },
    }
    for _, tool in ipairs(optional) do
      local has = vim.fn.executable(tool[1]) == 1
      report(lines, tool[1] .. ':', has and 'present -- ' .. tool[2] or 'not installed -- ' .. tool[2], has and true or nil)
    end

    -- ===== Plugins / parsers / LSP =====
    table.insert(lines, '')
    table.insert(lines, '## Ecosystem')
    local pack_base = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'pack')
    local plugin_dirs = vim.fn.glob(vim.fs.joinpath(pack_base, '*', 'opt', '*'), true, true)
    report(lines, 'plugins:', ('%d in vim.pack'):format(#plugin_dirs), #plugin_dirs > 0)

    local parsers_ok = pcall(function()
      local installed = require('nvim-treesitter').get_installed 'parsers'
      report(lines, 'TS parsers:', ('%d installed'):format(#installed), #installed >= 20 and true or nil)
      -- The community ones of Section 12: if any is missing, highlighting
      -- fails silently. bqn/qsharp/lean via TSUpdate + :TSInstall;
      -- mojo cannot come from there (the grammar does not declare its C++
      -- external scanner and `tree-sitter build` dies at the link) -- its
      -- .so is compiled by nvim-setup.sh.
      for _, name in ipairs { 'bqn', 'qsharp', 'lean' } do
        if not vim.tbl_contains(installed, name) then
          report(lines, 'parser ' .. name .. ':', 'NOT installed (register + :TSInstall)', false)
        end
      end
      if not vim.tbl_contains(installed, 'mojo') then
        report(lines, 'parser mojo:', 'NOT installed (built by nvim-setup.sh)', false)
      end
    end)
    if not parsers_ok then
      report(lines, 'TS parsers:', 'nvim-treesitter failed to load', false)
    end

    local mason_bin = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'bin')
    local mason_bins = vim.fn.glob(vim.fs.joinpath(mason_bin, '*'), true, true)
    report(lines, 'Mason:', ('%d executables installed'):format(#mason_bins), #mason_bins > 0 and true or nil)

    -- LSP: how many servers are DEFINED by Section 6 vs how many are
    -- alive in THIS session (zero is normal on an empty dashboard).
    local attached = vim.lsp.get_clients()
    local attached_names = {}
    for _, c in ipairs(attached) do
      table.insert(attached_names, c.name)
    end
    report(
      lines,
      'Live LSPs:',
      #attached > 0 and table.concat(attached_names, ', ') or 'none in this session',
      nil
    )

    -- ===== The config itself =====
    table.insert(lines, '')
    table.insert(lines, '## This file')
    local init_path = vim.fn.stdpath 'config' .. '/init.lua'
    local stat = vim.uv.fs_stat(init_path)
    if stat then
      local nlines = #vim.fn.readfile(init_path) -- readfile already returns lines
      report(lines, 'init.lua:', ('%d lines / %.0f KB'):format(nlines, stat.size / 1024), true)
    else
      report(lines, 'init.lua:', 'not found (first run from somewhere else?)', false)
    end
    local ms = (vim.uv.hrtime() - nvim_start_time) / 1e6
    report(lines, 'startup:', ('%.0f ms until :ConfigHealth ran'):format(ms), ms < 200 and true or nil)

    -- ===== Honest notes (state of things worth keeping in sight) =====
    table.insert(lines, '')
    table.insert(lines, '## Notes')
    table.insert(lines, ' - format-on-save: ' .. (vim.g.disable_autoformat and 'OFF (<leader>uf to re-enable)' or 'active'))
    table.insert(lines, ' - relativenumber: ' .. (vim.o.relativenumber and 'on (<leader>tr)' or 'off'))
    table.insert(lines, ' - :ConfigReload duplicates some autocmds (no group) -- restart for serious changes')
    table.insert(lines, ' - Missing system binaries: :CheckExternalDeps')
    table.insert(lines, ' - Per-language support: :LangSupport   -   :checkhealth for the native diagnostics')

    -- ===== Render in a split with checkhealth highlighting =====
    vim.cmd 'vsplit'
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_buf_set_name(buf, 'ConfigHealth')
    vim.bo[buf].buftype = 'nofile'
    vim.bo[buf].modifiable = false
    vim.bo[buf].filetype = 'checkhealth'
  end, { desc = 'Full config health check: runtimes, parsers, LSPs, plugins' })
end



-- ============================================================
-- SECTION 46: ROUND 3 SNIPPETS -- asm, SystemVerilog, Nim, Zig
-- friendly-snippets has NOTHING for these four (verified in its
-- repo: neither assembler nor SystemVerilog nor Nim nor Zig), and
-- Section 33 covered other rare ones. Here is the boilerplate that
-- really repeats in each one: program skeletons, syntax pieces and (in
-- SV) the always blocks that are THE 80% of the language.
--
-- Registered under 'asm' (GAS, .s/.S) and 'nasm' (.nasm) separately --
-- they are different syntaxes (AT&T vs Intel) and the snippets share
-- nothing beyond the idea.
-- ============================================================
do
  local ls = require 'luasnip'
  local s = ls.snippet
  local t = ls.text_node
  local i = ls.insert_node

  -- [[ GAS (.s/.S -- Linux's AT&T syntax) ]]
  ls.add_snippets('asm', {
    s('start', {
      t { '.section .text', '.globl _start', '_start:', '    ' },
      i(1, 'movq $60, %rax    # syscall exit'),
      t { '', '    xorq %rdi, %rdi    # return code 0', '    syscall', '' },
      i(0, '# more code above the exit'),
    }),
    s('fn', {
      i(1, 'name'),
      t { ':', '    pushq %rbp', '    movq %rsp, %rbp', '    ' },
      i(0, 'body'),
      t { '', '    movq %rbp, %rsp', '    popq %rbp', '    ret' },
    }),
    s('dat', {
      t { '.section .data', '' },
      i(1, 'label'),
      t ': .',
      i(2, 'quad'),
      t ' ',
      i(3, '0'),
    }),
    s('bss', {
      t { '.section .bss', '' },
      i(1, 'buffer'),
      t ': .',
      i(2, 'zero'),
      t ' ',
      i(3, '64'),
    }),
    s('cal', {
      t '    call ',
      i(1, 'printf'),
      t { '', '    # the result is left in %rax (and rdx for 128-bit)' },
    }),
  })

  -- [[ NASM (.nasm -- sintaxis Intel) ]]
  ls.add_snippets('nasm', {
    s('start', {
      t { 'section .text', 'global _start', '_start:', '    ' },
      i(1, 'mov rax, 60        ; syscall exit'),
      t { '', '    xor rdi, rdi        ; return code 0', '    syscall', '' },
      i(0, '; more code above the exit'),
    }),
    s('dat', {
      t { 'section .data', '' },
      i(1, 'msg'),
      t ' db ',
      i(2, '"hello", 10'),
      t { '', '' },
      i(3, 'len'),
      t ' equ $ - ',
      i(4, 'msg'),
    }),
    s('bss', {
      t { 'section .bss', '' },
      i(1, 'buf'),
      t ' resb ',
      i(2, '64'),
    }),
    s('sysw', {
      -- write(1, msg, len) on Linux x86_64: the usual register trio
      t { '    mov rax, 1         ; syscall write', '    mov rdi, 1         ; stdout', '    lea rsi, [' },
      i(1, 'msg'),
      t { ']', '    mov rdx, ' },
      i(2, 'len'),
      t { '', '    syscall' },
    }),
  })

  -- [[ SystemVerilog -- module with parameters, always_ff/comb, testbench ]]
  ls.add_snippets('systemverilog', {
    s('module', {
      t 'module ',
      i(1, 'name'),
      t { ' #(', '    parameter ' },
      i(2, 'W'),
      t { ' = 8', ') (', '    input  logic clk,', '    input  logic rst_n,', '    ' },
      i(3, 'input  logic [W-1:0] in'),
      t { ',', '    ' },
      i(4, 'output logic [W-1:0] out'),
      t { ');', '', '    ' },
      i(0, 'body'),
      t { '', 'endmodule' },
    }),
    s('ff', {
      t 'always_ff @(posedge ',
      i(1, 'clk'),
      t ' or negedge ',
      i(2, 'rst_n'),
      t { ') begin', '    if (!' },
      i(3, 'rst_n'),
      t { ') begin', '        ' },
      i(4, "out <= '0;"),
      t { '', '    end else begin', '        ' },
      i(0, 'out <= in;'),
      t { '', '    end', 'end' },
    }),
    s('comb', {
      t { 'always_comb begin', '    ' },
      i(0, 'out = in;'),
      t { '', 'end' },
    }),
    s('logic', {
      t 'logic [',
      i(1, 'W-1'),
      t ':0] ',
      i(2, 'name'),
      t ';',
    }),
    s('tb', {
      t 'module ',
      i(1, 'name'),
      t { '_tb;', '', '    logic clk = 0;', '    logic rst_n = 0;', '    ' },
      i(2, 'logic [7:0] in, out;'),
      t { '', '', '    ' },
      i(3, 'module'),
      t { ' dut (.*);', '', '    always #5 clk = ~clk;', '', '    initial begin', '        $dumpfile("' },
      i(4, 'tb.vcd'),
      t { '");', '        $dumpvars(0, ' },
      i(5, 'name'),
      t { '_tb);', '        rst_n = 0;', '        #12 rst_n = 1;', '        ' },
      i(0, '$display("listo"); $finish;'),
      t { '', '    end', 'endmodule' },
    }),
  })

  -- [[ Nim -- the compiled one that reads like Python ]]
  ls.add_snippets('nim', {
    s('proc', {
      t 'proc ',
      i(1, 'name'),
      t '*(',
      i(2, 'x: int'),
      t '): ',
      i(3, 'int'),
      t { ' =', '    ' },
      i(0, 'x'),
    }),
    s('type', {
      t { 'type', '  ' },
      i(1, 'Name'),
      t { '* = object', '    ' },
      i(0, 'field: int'),
    }),
    s('main', {
      t { 'proc main() =', '    ' },
      i(0, 'echo "hello Nim"'),
      t { '', '', 'main()' },
    }),
    s('when', {
      t 'when ',
      i(1, 'isMainModule'),
      t { ':', '    ' },
      i(0, 'main()'),
    }),
    s('for', {
      t 'for ',
      i(1, 'i'),
      t ' in 0..<',
      i(2, 'n'),
      t { ':', '    ' },
      i(0, 'echo i'),
    }),
    s('iter', {
      t 'iterator ',
      i(1, 'name'),
      t '*(',
      i(2, 'n: int'),
      t { '): int =', '    for i in 0..<n:', '        yield i' },
    }),
  })

  -- [[ Zig -- tests, errors and structs, the daily bread ]]
  ls.add_snippets('zig', {
    s('test', {
      t 'test ',
      i(1, '"describe the intent"'),
      t { ' {', '    ' },
      i(0, 'try std.testing.expect(true);'),
      t { '', '}' },
    }),
    s('fn', {
      t 'fn ',
      i(1, 'name'),
      t '(',
      i(2, 'a: u32'),
      t ') ',
      i(3, 'u32'),
      t { ' {', '    ' },
      i(0, 'return a;'),
      t { '', '}' },
    }),
    s('str', {
      t 'const ',
      i(1, 'Name'),
      t { ' = struct {', '    ' },
      i(0, 'field: u32,'),
      t { '', '};' },
    }),
    s('try', {
      i(1, 'variable'),
      t ' = try ',
      i(2, 'function()'),
      t ';',
    }),
    s('catch', {
      i(1, 'value'),
      t ' = ',
      i(2, 'function()'),
      t ' catch ',
      i(3, 'return error.Unexpected'),
      t ';',
    }),
    s('errdefer', {
      t { 'errdefer {', '    ' },
      i(0, 'std.log.warn("limpiando", .{});'),
      t { '', '}' },
    }),
  })
end

-- ============================================================
-- SECTION 47: UNIVERSAL SNIPPETS (EN) + THE :Snips VIEWER
-- Round 11 added 125 snippets with Spanish triggers for 23 languages;
-- round 12 removed them at your request: in code, English by
-- convention (friendly-snippets, Section 11, for the mainstream;
-- Sections 33/46 for the rare ones). Round 14 finished the job: the
-- five Spanish LaTeX snippets 33B still kept are gone too -- this
-- config is English-only now. From round 11 remain the two pieces
-- that do not depend on language:
--   * EN universals for ANY filetype: todo/fixme/note/
--     hdr, aware of the buffer's commentstring READ AT
--     EXPANSION time (function_node, not at load): '-- TODO: ' in
--     lua, '// ' in c, '# ' in sh...
--   * :Snips [filetype]: lists in ITS OWN window (the
--     :LangSupport pattern -- round 10's lesson: data that
--     only lives in an echo does not exist) everything registered
--     for the language.
-- Style note: explicit s/i/f nodes as in 33/33B/46 (no
-- parse_snippet: its escapes would break bash/js bodies).
-- ============================================================
do
  local ls = require 'luasnip'
  local s = ls.snippet
  local i = ls.insert_node
  local f = ls.function_node

  -- Prefix/suffix of the CURRENT buffer's comment, read at expansion
  -- time (function_node) -- this way 'todo' comments with -- in lua,
  -- // in c, # in sh... The '--' fallback covers filetypes with no commentstring.
  local function comment_lead()
    local cms = vim.bo.commentstring
    if cms == nil or cms == '' then
      cms = '-- %s'
    end
    local lead = (cms:gsub('%%s.*$', '')):gsub('%s+$', '')
    if lead == '' then
      lead = '--'
    end
    return lead .. ' '
  end

  local function comment_tail()
    local cms = vim.bo.commentstring
    if cms == nil or cms == '' then
      return ''
    end
    local tail = (cms:match('%%s(.*)$') or ''):gsub('^%s+', '')
    if tail == '' then
      return ''
    end
    return ' ' .. tail
  end

  -- [[ EN UNIVERSALS ]] (filetype 'all' = any buffer)
  ls.add_snippets('all', {
    s({ trig = 'todo', dscr = 'TODO comment' }, {
      f(function() return comment_lead() .. 'TODO: ' end),
      i(1, 'what needs doing'),
      f(function() return comment_tail() end),
    }),
    s({ trig = 'fixme', dscr = 'FIXME comment' }, {
      f(function() return comment_lead() .. 'FIXME: ' end),
      i(1, 'what is broken'),
      f(function() return comment_tail() end),
    }),
    s({ trig = 'note', dscr = 'NOTE comment' }, {
      f(function() return comment_lead() .. 'NOTE: ' end),
      i(1, 'something worth remembering'),
      f(function() return comment_tail() end),
    }),
    s({ trig = 'hdr', dscr = 'file header: name, date, author' }, {
      f(function()
        local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':t')
        if name == '' then
          name = 'filename'
        end
        return {
          comment_lead() .. name,
          comment_lead() .. 'Date: ' .. os.date '%Y-%m-%d',
          comment_lead() .. 'Author: ',
        }
      end),
      i(0),
    }),
  })

  -- ------------------------------------------------------------------
  -- :Snips [filetype] -- SEEING them (round 10's lesson: data that
  -- only lives in an echo "does not exist" for the user). Lists
  -- EVERYTHING registered for the filetype (this config's 33/33B/46/47
  -- + friendly-snippets's, if already loaded) in its own window, the
  -- :LangSupport pattern: a persistent nofile buffer rewritten in place, q closes,
  -- re-run without E937.
  -- ------------------------------------------------------------------
  local snips_buf

  local function snip_dscr(snip)
    local d = snip.dscr
    if d == nil then
      d = snip.trigger
    end
    if type(d) == 'table' then
      d = table.concat(d, ' ')
    end
    return tostring(d)
  end

  vim.api.nvim_create_user_command('Snips', function(opts)
    local ft = opts.args ~= '' and opts.args or vim.bo.filetype
    if ft == nil or ft == '' then
      vim.notify('Snips: no filetype in this buffer -- try :Snips python', vim.log.levels.WARN)
      return
    end

    local ok, list = pcall(function() return ls.get_snippets(ft) end)
    local ok_univ, list_univ = pcall(function() return ls.get_snippets 'all' end)
    local rows, rows_univ = {}, {}

    local function collect(target, trig, dscr)
      target[#target + 1] = string.format('%-14s %s', trig, dscr)
    end

    if ok then
      for _, snip in ipairs(list or {}) do
        collect(rows, tostring(snip.trigger or '?'), snip_dscr(snip))
      end
    end
    if ok_univ then
      for _, snip in ipairs(list_univ or {}) do
        collect(rows_univ, tostring(snip.trigger or '?'), snip_dscr(snip))
      end
    end
    table.sort(rows)
    table.sort(rows_univ)

    if #rows == 0 and #rows_univ == 0 then
      vim.notify(('Snips: nothing registered for "%s" yet'):format(ft), vim.log.levels.INFO)
      return
    end

    local lines = {
      ('Snippets available for "%s" -- %d total'):format(ft, #rows + #rows_univ),
      '',
      'Sources: friendly-snippets (Section 11) + this config (Sections',
      '33/33B/46 + the universal set below). friendly-snippets lazy-loads',
      'when a file of this filetype is opened, so :Snips <ft> from another',
      'buffer may show less until then.',
      'Expand: type the trigger and pick it in the completion menu (blink.cmp);',
      '        Tab jumps between the highlighted placeholders.',
      '',
      string.format('%-14s %s', 'TRIGGER', 'DESCRIPTION'),
    }
    vim.list_extend(lines, rows)
    if #rows_univ > 0 then
      vim.list_extend(lines, { '', 'Universal (any filetype):' })
      vim.list_extend(lines, rows_univ)
    end
    vim.list_extend(lines, { '', 'q closes this window' })

    if not (snips_buf and vim.api.nvim_buf_is_valid(snips_buf)) then
      snips_buf = vim.api.nvim_create_buf(false, true)
      pcall(vim.api.nvim_buf_set_name, snips_buf, 'Snips')
      vim.bo[snips_buf].buftype = 'nofile'
    end
    for _, win in ipairs(vim.fn.win_findbuf(snips_buf)) do
      pcall(vim.api.nvim_win_close, win, true)
    end
    vim.cmd 'vsplit'
    vim.api.nvim_set_current_buf(snips_buf)
    vim.bo[snips_buf].modifiable = true
    vim.api.nvim_buf_set_lines(snips_buf, 0, -1, false, lines)
    vim.bo[snips_buf].modifiable = false
    -- wrap off: one row per snippet; narrow terminals use zh/zl
    vim.wo.wrap = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = snips_buf, desc = 'Close the snippet list' })
  end, {
    nargs = '?',
    desc = 'Snippets available for the filetype, in a window',
    complete = function()
      return vim.fn.getcompletion('', 'filetype')
    end,
  })
end

-- ============================================================
-- QUICK REFERENCE -- ROUND 3 (everything added in this pass)
-- (the references for rounds 1-2 are at the end of the file; the
-- kickstart ones, untouched: <leader>sh help, s* pickers, gr* LSP, F5-F12)
--
--   SYNTAX OBJECTS AND JUMPS (Section 36 -- the 37 languages)
--     am / im          function: around / inner body
--     ac / ic          class-struct-module: around / inside
--     aC               comment: whole block
--     ]m [m ]M [M      next/previous function, at start/at end
--     ]] [[ ][ []      next/previous class, at start/at end
--     ]a / [a          next/previous argument
--     (the builtin ]m only worked for lua/python; this one works for all)
--
--   FILES AND PASTING (Sections 37-39)
--     -                oil: open the parent directory AS a buffer (:w applies
--     :Oil --float     same, floating        g? inside: oil's help
--     <leader>aa       add file to harpoon
--     <leader>am       marked-files menu (reorder / dd / <CR>)
--     <leader>a1-4     jump to marked file 1..4
--     <leader>ap / an  previous/next marked file
--     p P gp gP        paste via yanky (history of 100, persists)
--     <C-n> / <C-p>    after pasting: cycle through the history
--     <leader>sp       paste-history picker (with preview)
--
--   QUICKFIX, TODOs AND LSP (Sections 40-41)
--     > / <  (in qf)   expand / collapse the context of each entry
--     ]t / [t          next/previous TODO/FIXME/HACK/WARNING
--     <leader>st       all the project's TODOs (telescope)
--     <leader>sT       TODOs in Trouble (grouped by type)
--     (the lightbulb in the signcolumn announces code actions: gra)
--     (ts-autotag keeps html/tsx/vue/heex tag pairs in sync)
--
--   SQL (Section 42)
--     :DBUI            database drawer (writing = running)
--     :DBUIToggle      show/hide           :DBUIAddConnection  add one
--     vim.g.dbs        fixed connections in the config (see comment)
--
--   LOOSE QoL (Section 43)
--     <leader>bo       close every buffer except the current one
--     n / N            centered search matches (zzzv)
--     <leader>nj / nk  neotest: jump to the next/previous failed test
--     :Rename          rename the buffer's file (with an argument or
--                      by asking) -- the "save as" that was missing
--     <leader>s"       registers with visible content
--     <leader>s: / s;  command / search history
--     <leader>sM       man pages (sqlite3, docker, gcc...)
--     <leader>su       undo tree with a diff per state (telescope-undo)
--     (new files: sw=4 expandtab; make uses tabs; yaml/json/hcl sw=2)
--     (no automatic comment-leader when pressing o/O)
--
--   NEW SNIPPETS (Section 46 -- friendly-snippets does not ship them)
--     asm/nasm: start fn dat bss cal sysw   (GAS and NASM separately)
--     systemverilog: module ff comb logic tb (full testbench)
--     nim: proc type main when for iter
--     zig: test fn str try catch errdefer
--
--   COLORSCHEMES (Section 44)
--     <leader>uC       live preview (dracula + tokyonight +
--                      catppuccin + kanagawa and their variants)
--
--   CONFIG HEALTH (Section 45)
--     :ConfigHealth    full report: runtimes, parsers, live LSPs,
--                      plugins, init.lua and the state of the toggles
--
--   CHANGES TO EXISTING THINGS (fixes from this round)
--     mini.surround    now gza/gzd/gzf/gzF/gzh/gzr (before sa/sd/...:
--                      they collided with flash -> 300ms of waiting on
--                      every 's' jump; see the Section 4 comment)
--     <leader>sR       accepts VISUAL mode: search term pre-filled
--                      with the selection (grug-far auto-detect)
--     nvim-lint        +8 linters with a guard: selene (lua), hlint
--                      (haskell), swiftlint, solhint (solidity), credo
--                      (elixir), sqlfluff, ktlint, chktex (latex)
--     <leader>st       new (was free): TODOs in telescope
-- ============================================================

-- ============================================================
-- ROUND 4 (brief): npm -g -> bun -g, at the user's request
--   Section 1    ~/.bun/bin is prepended to $PATH: bun links the
--                 binaries of `bun add -g` there, NOT in /usr/bin like
--                 Neovim no encontraria mmdc/solhint/ansible-language-server
--   Section 21   the 3 `npm install -g` become `bun add -g`: mermaid-cli
--                 (mmdc), @ansible/ansible-language-server, solhint. Mason
--                 does NOT change: its npm packages (svlangserver, eslint...)
--                 keep being installed with the system's node/npm.
-- ============================================================

-- ============================================================
-- ROUND 5: fixes from the "nvim does not recognize those installs"
--   report (credo, sonarlint-ls and mojo after installing them right)
--   Section 1    ~/.local/bin + user-bins (~/.bun, ~/.cargo, ~/.mix/escripts,
--                 ~/.elan) prepended to $PATH: `uv tool install mojo`
--                 links mojo-lsp-server into ~/.local/bin, which Arch
--                 does NOT add to PATH on its own -- that was mojo's
--                 root cause. Same for pipx / cargo install / mix escript.
--   Section 18   credo guard: `mix archive.install hex credo` does NOT
--                 create its own binary and nvim-lint runs it as `mix credo`
--                 (cmd='mix' in its source, verified); the old
--                 executable('credo') guard was always false -> Elixir
--                 without lint.
--   Section 6    SonarLint: the AUR installs /usr/bin/sonarlint-ls, NOT
--                 'sonarlint-language-server' (that is the official zip/
--                 Mason name) -> the server never started. Now it detects
--   Section 21   credo (archive/escript) and sonarlint (both names)
--                 checks rewritten as custom checks; +java (the JVM).
-- ============================================================

-- ============================================================
-- ROUND 7: "the tools from bun add -g are not recognized"
--   Root cause (verified with bun 1.3.14): `bun add -g` links the
--   binaries into bun's "global bin dir", which is NOT fixed -- it
--   depends on HOW bun itself was installed (`bun pm -g bin` prints
--   it; BUN_INSTALL and BUN_INSTALL_BIN relocate it). With [extra]'s
--   (pacman) bun it is ~/.bun/bin... and pacman does NOT add that dir
--   to the shell's PATH (bun's official curl installer WOULD edit the
--   terminal mmdc/solhint/ansible-language-server dan "command not
--   rc files) -> "command not
--   Section 1    (the real membership fix) the old `PATH:find(dir)` gave
--                 a false positive by SUBSTRING (an entry like
--                 ~/.bun/bin-extra was enough to skip the prepend);
--                 now an exact entry delimited by ':' is required.
--                 Besides, BUN_INSTALL_BIN and BUN_INSTALL..'/bin' are
--                 prepended if bun was installed with those vars set.
--   Section 21   comments of mmdc/solhint/ansible-ls: the exact command
--                 to expose ~/.bun/bin in the SHELL + a reminder about
--                 puppeteer's Chrome (bun skips its postinstall).
--   install-deps.sh  new section 7: installs the 3 JS packages with
--                 `bun add -g` (idempotent, detecting the real bin dir
--                 with `bun pm -g bin`) + section 8 that adds the
--                 missing user-bins to ~/.profile and the shell's rc.
-- ============================================================

-- ============================================================
-- ROUND 8: "I use Nushell" + "bun installed via paru -- does it recognize
--   them now?" Short answer: YES -- inside Neovim since round 4/7
--   (Section 1 prepends ~/.bun/bin regardless of the shell), and both
--   pacman's bun and the AUR/paru one link globals to the SAME place
--   (~/.bun/bin; the [extra] package's file list verified: only
--   usr/bin/bun + completions, no profile.d, no BUN_INSTALL). What was
--   missing was the SHELL: Nushell ignores .profile/.bashrc/.zshrc (it
--   is not POSIX), so round 7's fix did not help you in the terminal.
--   Verified with nushell 0.115.1 (sandbox, real binary):
--     * env.nu loads in EVERY interactive session (login or not) and in
--       `nu -l`; config.nu as well (the current docs even recommend
--       putting the environment there); login.nu only for login shells.
--     * '~' does NOT expand in nu strings -> use "$(($nu.home-dir)/...)".
--     * $nu.home-path was renamed to $nu.home-dir a few versions ago.
--   Section 21   mmdc comment: PATH fix for Nushell first (your case),
--                 bash/zsh second.
--   install-deps.sh  section 8: the Nushell branch (ensure_nushell_path
--                 writes $env.PATH = ($env.PATH | prepend "...") in
--                 env.nu; creates ~/.config/nushell/ if your login shell is
--                 nu; and it also patches nu's config if you use it
--                 from inside bash/zsh).
-- ============================================================

-- ============================================================
-- ROUND 9: "I could not install clingo, not with paru or uv"
--   Verified with clingo 5.8.2 (a real install in a sandbox):
--     * `uv tool install clingo` / `uvx clingo` -> "No executables are
--       provided by package clingo": the PyPI wheel (manylinux
--       cp39-cp314) does NOT declare console scripts. The solver ships
--       PYTHON MODULE (python -m clingo; libclingo/libclasp embedded
--       inside _clingo*.so) -> there is no entry point to link
--       ~/.local/bin. `pipx install clingo` fails the same way ("No apps
--       associated with package clingo") -- the PREVIOUS
--       recommendation of install-deps.sh (pipx) was wrong: it was
--     * AUR `clingo`: a C++ build from source with a broken PKGBUILD (the
--       paru error you reported), and it is NOT in official repos
--       (verified against packages.archlinux.org).
--   SOLUTION (tested E2E solving a real .lp): dedicated venv +
--       shim ~/.local/bin/clingo -> `exec python -m clingo`. clingo ALREADY
--       integrates gringo+clasp: no separate binaries needed.
--   Section 21   clingo's check_bin points to install-deps.sh sec. 3
--                 (it used to say pipx, which fails too).
--   Neovim needs nothing new: Section 1 has prepended ~/.local/bin
--       since round 5 -> :term clingo %, <leader>rr and the check
--       work with the shim as is.
-- ============================================================

-- ============================================================
-- ROUND 10: "there were other languages there, right? why don't I see
--   them anymore?" Nothing was removed: the 37 languages are ALL still
--   in the config (Section 6 = LSPs, Section 6B = the four without
--   Sections 33/33B/34/46 = snippets and templates, install-deps.sh =
--   the toolchains). What was missing was SEEING them:
--     * :LangSupport painted the matrix (37 rows x ~120 columns) with
--       nvim_echo to the message area -- noice and the cmdline TRUNCATE
--       it (it never fit whole) and :messages is wiped on every restart ->
--       "the languages were there and now I don't see them" depended on the day.
--     * FIX: the matrix now opens in its own window (vsplit + a nofile
--       buffer, same pattern as :ConfigHealth): the 37 rows always
--       visible, wrap off so the columns stay columns,
--       q to close, re-run without buffer-name collisions.
--       :LangSupport <language> is still a short echo card (that one
--       does fit).
--     * README.md: rewritten with the full map of the 37 (which LSP
--       each one has and how to install it) + install guide + the
--       bun/Nushell/clingo notes that were already there.
-- ============================================================

-- ============================================================
-- ROUND 11: "I need snippets in English and Spanish"
--   The ENGLISH side already existed (friendly-snippets for the
--   mainstream, Sections 33/46 for the rare ones); the SPANISH one only
--   had LaTeX (33B). Section 47 completed the map:
--     * 125 snippets with Spanish-language triggers (the Spanish
--       words for function, class, print, loop, if/else, main, struct,
--       interface, test, exception, switch, case...) for 23 of the 37 languages
--       -- same concept, same trigger in all of them, and being Spanish
--       words they never collided with the English triggers: both
--       languages coexisted and were picked by description in blink.cmp
--       (the ES ones carry "(ES)" at the end of the description).
--     * Universals for ANY filetype that read the buffer's
--       commentstring AT EXPANSION time (function_node, not at load):
--       fixme/note/hdr (EN) and pendiente/corregir/nota/cabecera (ES).
--     * :Snips [filetype]: everything available for the language in
--       its own window (the :LangSupport pattern), with trigger,
--       language and description -- round 10's lesson again: if it is
--       VE, no existe.
-- ============================================================

-- ============================================================
-- ROUND 12: "put the LaTeX snippets in English and the rest back
-- to English, with no Spanish version... except where it makes
-- sense to have one".
--   * Section 33B rewritten: the full ENGLISH set (13: thm/lemma/
--     defn/proof/eq/align/cases/itemize/enumerate/fig/tab/sec/
--     cref) with the standard amsthm names and English placeholders,
--     English, + the reduced SPANISH set with the only ones whose RESULT
--     is Spanish: the theorem environments your preamble
--     defines (teo/lema/def/dem/nota, tagged "(ES)"). LaTeX is
--     the only language where Spanish makes sense: there you
--     write in Spanish; code, in English by convention.
--   * Section 47: the 125 ES snippets for 23 languages were removed
--     along with the 4 ES universals (pendiente/corregir/nota/cabecera).
--     The EN universals (todo/fixme/note/hdr) and the :Snips viewer
--     (its own window) survive, both independent of
--     language.
--   * The English triggers do not collide with friendly latex.json
--     (which already uses "item": hence itemize/enumerate) nor with
--     the Spanish ones (thm/teo, lemma/lema, defn/def, proof/dem).

-- ============================================================
-- ROUND 13: "absolutely everything in this config in English; only
--   leave in Spanish what we discussed"
--   * Full-file translation: 1,072 comment lines + 68 special lines
--     (section banners, keymap descriptions, :CheckExternalDeps
--     messages, DAP prompts, :Skel templates, the ES snippet dscrs)
--     converted to English, changelog included (ROUND 4-12), together
--     with every Spanish section banner of the file.
--   * Spanish survives ONLY in the agreed place: the bodies of the
--     five Spanish LaTeX snippets (33B) -- \begin{teorema},
--     \begin{lema}, \begin{definicion}, Demostracion, \begin{nota}
--     and their Spanish placeholders. Their descriptions are now
--     English ("theorem env for Spanish preambles (ES)") so the UI
--     stays one language; the "(ES)" tag is kept (:Snips and its
--     ES/EN counts depend on it).
--   * README.md stays in Spanish (it is YOUR documentation);
--     install-deps.sh was translated too (it is part of the kit).
-- ============================================================

-- ============================================================
-- ROUND 14: "better that nothing survives -- absolutely everything
--   in English"
--   * The five Spanish LaTeX snippets of 33B (teo/lema/def/dem/nota)
--     removed at your request, together with their "(ES)" tags, the
--     Spanish banner text and the ES/EN split of :Snips (plain totals
--     + a trigger/description table now). LaTeX keeps the 13 standard
--     amsthm English snippets; a document needing Spanish environments
--     gets them from ITS preamble (\newtheorem{teorema}...), as always.
--   * Language settings anglicized to match: ltex now checks 'en-US'
--     (was 'es' -- it would have flagged English prose as broken
--     Spanish) and spelllang is 'en' (was 'es,en'); the 'spell-prosa'
--     augroup is 'spell-prose' now.
--   * Round 13's lexicon had holes: the leftover Spanish it missed
--     (quick reference, Section 47's banner, :LangSupport cards,
--     CheckExternalDeps hints, two broken re-flows in the changelog)
--     swept and fixed; the 'hecho' ASP placeholder is 'fact'.
--   * README.md translated to English: the whole kit (init.lua +
--     install-deps.sh + README.md) is English-only now.
-- ============================================================

-- ============================================================
-- ROUND 15: two runtime errors reported on Arch + Wayland
--   * "Gtags-cscope: This vim does not include cscope support."
--     That message is gtags-cscope.vim's load-time warning when the
--     editor has no cscope; Neovim never had cscope (Vim 9 on Arch
--     does -- its binary was checked). The global package ships the
--     plugin into /usr/share/vim/vimfiles/plugin/ and it reaches
--     nvim whenever that path lands on the runtimepath. Section 1
--     now pre-sets g:loaded_gtags_cscope (the plugin's own first
--     guard) so it exits before printing; gtags.vim (the `global`
--     CLI integration, no cscope needed) is untouched. Verified E2E
--     with the real gtags-cscope.vim 6.7 sourced by nvim 0.11.5.
--   * "clipboard: error: Nothing is copied" -- wl-clipboard 2.3.0's
--     wl-paste calls bail("Nothing is copied") (stderr, exit 1) when
--     the Wayland clipboard is empty, and Nvim's s:try_cmd turns any
--     failed provider command into "clipboard: error: <first line>"
--     on EVERY read of an empty + register (yanky ring sync, `p`,
--     getreg('+')). Section 1 now sets g:clipboard whose paste
--     commands are wrapped in sh -c '... 2>/dev/null || true': an
--     empty clipboard reads as an empty register instead of an
--     error. The copy commands and cache_enabled mirror Nvim's own
--     definitions (wl-clipboard / xsel / xclip priority preserved;
--     tmux, SSH, macOS, Windows, Termux keep Nvim auto-detection).
--     Paste MUST stay argv lists, not Lua functions -- a funcref
--     paste entry silently breaks the yank -> clipboard sync
--     (verified: yanks stop reaching wl-copy while setreg still
--     works, so it is easy to miss). Verified E2E with nvim 0.11.5
--     + a mock wl-clipboard faithful to the real empty/exit-1
--     behavior: error gone, content roundtrips, and post-VimEnter
--     yanks still reach the system clipboard.
-- ============================================================

-- ============================================================
-- ROUND 16: "every time I go to another window nvim stops
-- responding and I can't do anything; it happens when I enter
-- a file"
--   Root cause (reproduced E2E against a real nvim 0.12.5 with
--   the full config and a wl-paste that never exits): Nvim
--   executes the clipboard provider's paste command SYNCHRONOUSLY
--   inside every read of the + register. yanky's
--   system_clipboard.sync_with_ring (on since round 2's Section
--   39) registers FocusLost/FocusGained autocmds that call
--   getreg('+') -- 500 ms after you leave the window and again
--   on regaining focus. A hung wl-paste (dead clipboard owner,
--   degraded compositor, SSH-forwarded X11 selection) therefore
--   wedged the editor on every window switch; `p`, :reg and any
--   getreg('+') wedged it the same way. Repro numbers: with the
--   hung mock, `p` NEVER returned -- input loop blocked, not
--   recoverable with Esc/Enter; window switching froze nvim
--   silently in the background half a second after you left.
--   * Section 1: every paste command (wl-paste / xsel / xclip)
--     is built by paste_argv() = sh -c 'timeout 2 <tool>
--     2>/dev/null || true' -- round 15's empty-tolerance
--     preserved, hang bounded to 2 s. Copy commands stay
--     unwrapped: the X11/Wayland selection owner must survive
--     to serve the data (a timeout there would make copied
--     content evaporate).
--   * Section 39: yanky sync_with_ring = false -- focus
--     switches never touch the clipboard now. Re-enable (safe,
--     costs <= 2 s per switch on a broken clipboard) if you
--     want external copies to join the ring.
--   * :ConfigHealth reports both facts (provider name + the
--     focus-sync line); README.md documents the freeze in its
--     Troubleshooting section.
-- ============================================================

-- ============================================================
-- NEXT STEPS + QUICK REFERENCE (rounds 2-3)
-- The config already covers: 37 languages (:LangSupport), debugging in
-- 11 of them, formatting/lint where it exists, a universal runner, own
-- snippets for the rare ones (LaTeX included), :Skel templates
-- and -- since round 3 -- treesitter textobjects in the 37 languages,
-- oil/harpoon/yanky, executable SQL (:DBUI) and :ConfigHealth. What is
-- LEFT outside, on purpose:
--
--   - vimtex            full-IDE LaTeX (persistent viewer,
--                       continuous builds). Today: tectonic + synctex +
--                       snacks.image already cover 80% with zero plugins.
--   - nvim-metals       Scala extras (DAP against sbt suites).
--   - typescript-tools  tsserver's own API (richer organize imports,
--                       file rename). Today: ts_ls is enough.
--   - Mojo/Julia/Haskell DAP: the community story is too green to wire
--                       blindly -- when something stable appears, it is
--                       one line in Section 29.
--
-- ---------------------------------------------------------------------
-- QUICK REFERENCE of what was added in the two improvement rounds
-- (kickstart's original keymaps remain untouched: <leader>sh searches
-- help, <leader>s* are pickers, gr* are LSP actions, <F5>-<F12> debug)
--
--   RUN (Section 27)
--     <leader>rr     run the buffer with its interpreter
--     <leader>ri     open the language's REPL (julia, iex, ghci, swipl)
--     <leader>rl     repeat the last execution
--     :RunFile / :RunREPL / :MznRun
--
--   UI (Sections 30 and 4)
--     <leader>uw     window wrap          <leader>us   spell on/off
--     <leader>ud     diagnostics text     <leader>uf   format-on-save
--     <leader>uC     colorscheme preview  <leader>tr   relativenumber
--     <leader>w*     splits: v/h create, c/o close, +/-/> resize
--     <leader>y p/f/n   copy relative/absolute path/name
--     <leader>s j/m     jumplist and marks in telescope
--     < / > in visual   indent without losing the selection
--
--   GIT (Sections 4, 17 and 31)
--     ]h / [h          jump hunks
--     <leader>h s/r/S/R/u/p/b/d/D   stage/reset/preview/blame/diff
--     <leader>tb       virtual line blame
--     <leader>g g/y/d/h/q   lazygit / permalink / diffview / history
--     <leader>sR       find-and-replace in the project (grug-far)
--
--   DEBUG (Sections 7, 13 and 29)
--     F5/F10/F11/F12   continue/over/into/out
--     <leader>d b/u/T/p/r   breakpoint / ui / terminate / pause / REPL
--     <leader>dl       osv server (debug THIS init.lua)
--     <leader>n r/f/d/w/S/s/o/p   neotest: run/file/debug/watch/...
--
--   LSP / LANGUAGES (Sections 6, 28 and 32)
--     <leader>l i/r/l   LspInfo / LspRestart / LspLog
--     <leader>lb/lf     LaTeX: build (tectonic) / synctex to the PDF
--     :LangSupport      matrix of the 37 (own window; <Tab> completes)
--     :Skel             language template in an empty buffer
--     :Snips            language snippets, in a window
--
--   MAINTENANCE
--     :ConfigStats     startup ms / plugins / parsers / live LSPs
--     :ConfigEdit      open this file
--     :ConfigReload    hot reload (with caveats)
--     :PackUpdate      update plugins
--     :CheckExternalDeps  missing system binaries
--
-- ---------------------------------------------------------------------
-- Real maintenance:
--   :PackUpdate / :lua vim.pack.update()   update plugins
--   :CheckExternalDeps                    system binaries
--   :LangSupport                          map of the 37 languages
--   :ConfigStats                          weight/metrics of the config
--   :checkhealth                          Neovim's own diagnostic
-- ============================================================

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
