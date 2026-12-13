# Quick reference

Custom keymaps and commands of this config. Kickstart's originals are
unchanged: `<leader>sh` searches help, `<leader>s*` are pickers, `gr*` are LSP
actions and `<F5>`-`<F12>` drive the debugger. The section numbers match the
files in `lua/oryx/sections/` (`:ConfigEdit <section>` opens one).

## Run (27)

| Key / command | Action |
| --- | --- |
| `<leader>rr` | Run the buffer with its interpreter |
| `<leader>ri` | Open the language's REPL (julia, iex, ghci, swipl) |
| `<leader>rl` | Repeat the last run |
| `:RunFile` `:RunREPL` `:MznRun` | Command versions |

## UI (4, 30)

| Key | Action |
| --- | --- |
| `<leader>uw` / `<leader>us` | Toggle wrap / spell |
| `<leader>ud` / `<leader>uf` | Toggle diagnostic text / format on save |
| `<leader>uC` | Colorscheme preview (dracula, tokyonight, catppuccin, kanagawa) |
| `<leader>tr` | Toggle relative numbers |
| `<leader>w` `v/h/c/o/+/-/>` | Splits: create, close, resize |
| `<leader>y` `p/f/n` | Copy relative path / absolute path / file name |
| `<leader>sj` / `<leader>sm` | Jumplist / marks |
| `<` / `>` (visual) | Indent keeping the selection |

## Git (4, 17, 31)

| Key | Action |
| --- | --- |
| `]h` / `[h` | Next / previous hunk |
| `<leader>h` `s/r/S/R/u/p/b/d/D` | Stage, reset, preview, blame, diff |
| `<leader>tb` | Virtual-line blame |
| `<leader>g` `g/y/d/h/q` | lazygit, permalink, diffview, file history, close |
| `<leader>sR` | Project find and replace (grug-far; visual pre-fills the term) |

## Debug and tests (7, 13, 29, 43)

| Key | Action |
| --- | --- |
| `F5` `F10` `F11` `F12` | Continue, over, into, out |
| `<leader>d` `b/u/T/p/r` | Breakpoint, UI, terminate, pause, REPL |
| `<leader>dl` | osv server (debug this config) |
| `<leader>n` `r/f/d/w/S/s/o/p` | neotest: run, file, debug, watch, ... |
| `<leader>nj` / `<leader>nk` | Next / previous failed test |

## LSP and languages (6, 28, 32)

| Key / command | Action |
| --- | --- |
| `<leader>l` `i/r/l` | LspInfo, LspRestart, LspLog |
| `<leader>lb` / `<leader>lf` | LaTeX build (texlab) / forward search to the PDF |
| `:LangSupport [lang]` | Support matrix of the 39 languages |
| `:Skel` | Language template in an empty buffer |
| `:Snips [ft]` | Snippets of a filetype in a window |

## Text objects (36)

| Key | Action |
| --- | --- |
| `am` / `im` | Function |
| `ac` / `ic` | Class, struct or module |
| `aC` | Comment block |
| `]m [m ]M [M` | Next / previous function start / end |
| `]] [[ ][ []` | Next / previous class start / end |
| `]a` / `[a` | Next / previous argument |

## Files and registers (37-39)

| Key | Action |
| --- | --- |
| `-` | oil: parent directory as a buffer (`:w` applies, `g?` help) |
| `<leader>aa` / `<leader>am` | Harpoon: add file / menu |
| `<leader>a1`-`4`, `<leader>ap/an` | Harpoon: jump / previous / next |
| `p P gp gP`, then `<C-n>`/`<C-p>` | Paste with yanky and cycle history |
| `<leader>sp` | Paste history |

## Quickfix, TODOs, SQL (40-42)

| Key / command | Action |
| --- | --- |
| `>` / `<` (in quickfix) | Expand / collapse context |
| `]t` / `[t` | Next / previous TODO |
| `<leader>st` / `<leader>sT` | TODOs in Telescope / Trouble |
| `:DBUI` `:DBUIToggle` `:DBUIAddConnection` | Database UI |

## Misc (43)

| Key / command | Action |
| --- | --- |
| `<leader>bo` | Close every other buffer |
| `:Rename [name]` | Rename the buffer's file |
| `<leader>s"` `<leader>s:` `<leader>s;` | Registers, command history, search history |
| `<leader>sM` / `<leader>su` | Man pages / undo tree |
| mini.surround | `gza gzd gzf gzF gzh gzr` (not `s*`, which is flash) |

## Maintenance (35, 45)

| Command | Action |
| --- | --- |
| `:ConfigEdit [section]` | Open `init.lua` or a section file |
| `:ConfigReload` | Reload the config (with caveats) |
| `:ConfigStats` / `:ConfigHealth` | Startup metrics / full report |
| `:PackUpdate` | Update plugins (`vim.pack.update()`) |
| `:CheckExternalDeps` | Missing system binaries |

## Design notes

- Clipboard paste commands are wrapped in `timeout 2 ... || true`: an empty
  clipboard reads as an empty register and a hung `wl-paste` can no longer
  freeze Neovim. yanky's `sync_with_ring` is off for the same reason.
- `g:loaded_gtags_cscope` and `g:load_black` are preset so the system Vim
  plugins from `global` and `python-black` do not run (Neovim has no cscope;
  black.vim loads the Python provider, ~100 ms, and conform formats with ruff).
- `~/.local/bin` and the bun/cargo/mix/elan user bin dirs are prepended to
  `$PATH` inside Neovim, so tools installed there work regardless of the shell.
