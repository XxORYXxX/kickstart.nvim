-- ============================================================
-- SECTION 27: RUNNER UNIVERSAL -- <leader>rr / <leader>ri
-- Run the current buffer with the interpreter it deserves, or open a
-- REPL, without typing :!python3 % or memorizing anything. A single
-- RUNNERS table governs the 25+ interpretable filetypes of your list
-- of 39 languages; the compiled ones (C/C++/Rust/Zig/Swift...) have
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

---@param bin string binario a comprobar
---@return boolean
local function have(bin) return vim.fn.executable(bin) == 1 end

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
  -- The other shell dialects run with their own interpreter
  -- (<leader>rr), same executable() guard as every other entry.
  zsh = {
    cmd = { 'zsh' },
  },
  fish = {
    cmd = { 'fish' },
    repl = { 'fish' }, -- fish's REPL is the shell itself (like nu)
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
      if vim.api.nvim_buf_is_valid(ev.buf) then vim.api.nvim_buf_delete(ev.buf, { force = true }) end
    end,
  })
  vim.cmd 'startinsert'
end

---Resolves the current buffer's runner. Returns the entry or nil (+warning).
---@return table|nil
local function current_runner()
  local entry = RUNNERS[vim.bo.filetype]
  if not entry then
    vim.notify(('Runner: no entry for "%s" (see Section 27 comments)'):format(vim.bo.filetype), vim.log.levels.INFO)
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
  if vim.bo.modifiable and vim.bo.modified then vim.cmd 'silent write' end
  return file
end

local function run_file()
  local entry = current_runner()
  if not entry then return end
  if not have(entry.cmd[1]) then
    vim.notify(('Runner: "%s" not in $PATH (see :CheckExternalDeps)'):format(entry.cmd[1]), vim.log.levels.WARN)
    return
  end
  local file = save_current_file()
  if not file then return end
  local parts = vim.list_extend(vim.deepcopy(entry.cmd), { file })
  last_cmd = parts
  open_term(parts)
end

local function run_repl()
  local entry = current_runner()
  if not entry then return end
  -- Priority: repl_file (REPL + consulted file) > repl > cmd as REPL.
  local parts
  if entry.repl_file then
    local file = save_current_file()
    if not file then return end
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
