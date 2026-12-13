-- ============================================================
-- SECTION 1: OPTIONS
-- Core Neovim settings, leaders, options, basic keymaps, basic autocmds
-- ============================================================

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- GNU Global (pacman -S global) drops gtags-cscope.vim into
-- /usr/share/vim/vimfiles/plugin/. Neovim has no cscope support at all
-- (has('cscope') == 0), so whenever that plugin reaches the runtimepath
-- it prints "Gtags-cscope: This vim does not include cscope support."
-- at startup. Pre-setting the plugin's own guard variable (its FIRST
-- check, before the message) makes it exit silently; gtags.vim -- the
-- plain `global` CLI integration, which needs no cscope -- is untouched.
-- If you also use plain Vim and see the message there, add to ~/.vimrc:
--   let g:loaded_gtags_cscope = 1
vim.g.loaded_gtags_cscope = 1

-- python-black drops black.vim into the same directory; just sourcing it
-- starts the Python 3 provider (~100 ms of startup). Formatting Python is
-- conform + ruff's job here (Section 10), so skip it via its own guard.
vim.g.load_black = 1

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
--  Reading an EMPTY system clipboard no longer errors out.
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
--  A HUNG clipboard tool must never wedge the editor: Nvim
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
  local prefix = vim.fn.executable 'timeout' == 1 and 'timeout 2 ' or ''
  return { 'sh', '-c', prefix .. tool .. ' 2>/dev/null || true' }
end
if vim.env.WAYLAND_DISPLAY and vim.fn.executable 'wl-copy' == 1 and vim.fn.executable 'wl-paste' == 1 then
  vim.g.clipboard = {
    name = 'wl-clipboard (empty-tolerant + hang-proofed)',
    copy = {
      ['+'] = { 'wl-copy', '--type', 'text/plain' },
      ['*'] = { 'wl-copy', '--primary', '--type', 'text/plain' },
    },
    paste = {
      ['+'] = paste_argv 'wl-paste --no-newline',
      ['*'] = paste_argv 'wl-paste --no-newline --primary',
    },
    cache_enabled = 1,
  }
elseif vim.env.DISPLAY and vim.fn.executable 'xsel' == 1 then
  vim.g.clipboard = {
    name = 'xsel (empty-tolerant + hang-proofed)',
    copy = {
      ['+'] = { 'xsel', '--nodetach', '-i', '-b' },
      ['*'] = { 'xsel', '--nodetach', '-i', '-p' },
    },
    paste = {
      ['+'] = paste_argv 'xsel -o -b',
      ['*'] = paste_argv 'xsel -o -p',
    },
    cache_enabled = 1,
  }
elseif vim.env.DISPLAY and vim.fn.executable 'xclip' == 1 then
  vim.g.clipboard = {
    name = 'xclip (empty-tolerant + hang-proofed)',
    copy = {
      ['+'] = { 'xclip', '-quiet', '-i', '-selection', 'clipboard' },
      ['*'] = { 'xclip', '-quiet', '-i', '-selection', 'primary' },
    },
    paste = {
      ['+'] = paste_argv 'xclip -o -selection clipboard',
      ['*'] = paste_argv 'xclip -o -selection primary',
    },
    cache_enabled = 1,
  }
end
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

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

-- User binary directories at the front of the session $PATH.
-- EVERY executable() guard in this config depends on this:
--   ~/.local/bin    `uv tool install` (mojo/mojo-lsp-server/mblack
--                   live there) + `go install`. Arch does NOT add
--                   it on its own (unlike Debian) and uv only
--                   SUGGESTS it when installing: without this Neovim
--                   inherits a PATH without the dir and "does not
--                   recognize" those installs.
--   ~/.bun/bin      binaries from `bun add -g` (mmdc, solhint,
--                   ansible-language-server) -- npm put them in /usr/bin,
--                   bun does NOT. (verified with bun 1.3): the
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
-- Shell-agnostic: this mutates THIS Neovim session's env
-- directly, so it behaves the same launched from bash, zsh or Nushell
-- (your shell) -- what env.nu does only affects nu itself.
if vim.env.PATH then
  local user_bins = {
    '~/.local/bin',
    '~/.bun/bin',
    '~/.cargo/bin',
    '~/.mix/escripts',
    '~/.elan/bin',
  }
  -- bun's real global bin dir: BUN_INSTALL_BIN overrides it
  -- outright, BUN_INSTALL relocates ~/.bun -- ask both env vars.
  if vim.env.BUN_INSTALL_BIN and vim.env.BUN_INSTALL_BIN ~= '' then table.insert(user_bins, vim.env.BUN_INSTALL_BIN) end
  if vim.env.BUN_INSTALL and vim.env.BUN_INSTALL ~= '' then table.insert(user_bins, vim.env.BUN_INSTALL .. '/bin') end
  for _, dir in ipairs(user_bins) do
    local d = vim.fn.expand(dir)
    -- exact per-entry membership: the old `PATH:find(d)`
    -- matched SUBSTRINGS, so an entry like ~/.bun/bin-extra made the
    -- check believe ~/.bun/bin was already present.
    if vim.uv.fs_stat(d) and not (':' .. vim.env.PATH .. ':'):find(':' .. d .. ':', 1, true) then vim.env.PATH = d .. ':' .. vim.env.PATH end
  end
end

-- :grep with ripgrep when available: same power as telescope's
-- live_grep but with output to the native quickfix (navigable with
-- ]q/[q, built-in since 0.11). --smart-case respects the
-- ignorecase/smartcase configured above. Without rg in $PATH, the
-- system grep stays as it always was.
if vim.fn.executable 'rg' == 1 then
  vim.o.grepprg = 'rg --vimgrep --smart-case'
  vim.o.grepformat = '%f:%l:%c:%m'
end

-- Relative-number toggle: belongs to the option above, but lives
-- in the <leader>t ([T]oggle) group, next to zen/markdown/blame/inlay hints.
vim.keymap.set('n', '<leader>tr', function() vim.o.relativenumber = not vim.o.relativenumber end, { desc = '[T]oggle [R]elativenumber' })
