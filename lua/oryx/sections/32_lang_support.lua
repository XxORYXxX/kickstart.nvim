-- ============================================================
-- SECTION 32: :LangSupport -- the map of the 39 languages
-- A single command answers "what support does X have in this config?"
-- without digging through the whole config or remembering which
-- section it was.
--
--   :LangSupport           -- summary matrix: LSP / TS parser / format /
--                             DAP / test / run, for all 39 -- opens its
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
  { 'Zsh', false, true, false, false, false, 'zsh / <leader>rr' },
  { 'Fish', false, true, 'fish_indent', false, false, 'fish / <leader>rr' },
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
  Rust = "rust-analyzer runs clippy (not check) on save; crates.nvim adds inline versions in Cargo.toml; DAP via codelldb asking for the binary; cross-compilation: use the project's .cargo/config.toml, leave the global config alone.",
  TypeScript = 'ts_ls and denols auto-exclude each other per project (lspconfig changelog); .tsx files need the tsx parser (already installed); Chrome debugging via pwa-chrome pointing at localhost:4200 (Angular); bun runs .ts directly through <leader>rr.',
  Python = "pyright = types, ruff = lint + imports + format (ruff's hover is off so K keeps giving pyright's); neotest-python with justMyCode=false to see variables inside pytest; debugpy from Mason via nvim-dap-python.",
  Dart = 'flutter-tools manages ALL of dartls (there is no entry in `servers` on purpose: two dartls = known bug); :FlutterRun/:FlutterDebug go through the same dap-ui as the rest; the dart parser highlights .dart without flutter.',
  ['C'] = 'clangd with --clang-tidy and --background-index; cmake-tools exports compile_commands.json (symlink) which feeds clangd; competitest compiles with -std=c17 -O2 -Wall -Wextra -Wshadow (judge flags).',
  ['C++'] = 'Same as C with -std=c++17; neotest-ctest runs GoogleTest/Catch2/doctest if you register them with gtest_discover_tests() in the CMakeLists.',
  ['C#'] = 'roslyn.nvim (not omnisharp) loads on opening .cs; needs dotnet-sdk; netcoredbg debugs asking for the binary from bin/Debug/ after dotnet build; Mason: roslyn from the Crashdummyy registry.',
  Go = 'gopls + delve were already on your system; nvim-lint adds golangci-lint and staticcheck; neotest-golang hooks <leader>nd to the same delve; go run for a standalone main via the runner.',
  SQL = "sqlls (MySQL) ONLY attaches if .sqllsrc.json exists at the project root -- without it, total silence (server behavior, not config); conform's sql_formatter sorts SELECTs on save.",
  NuShell = 'the .nu filetype had to be declared by hand (Neovim does not ship it); the LSP lives INSIDE the nu binary (not a Mason package); nufmt via pip; the LSP itself publishes the parse diagnostics on save (verified: no nvim-lint entry exists for nu ON PURPOSE, it would double-report).',
  Bash = 'bashls + shellcheck (nvim-lint) + shfmt (conform) + bashdb to debug whole scripts with F5 ; #!/bin/sh and #!/bin/bash share the same filetype: sh; a buffer with neither a shebang nor a `# shellcheck shell=` directive is linted as bash instead of only getting SC2148.',
  Zsh = "shellcheck does NOT speak zsh (SC1071 noise at best) -- wired the nvim-lint builtin instead: `zsh --no-exec --no-rcs --no-globalrcs <file>`, a pure syntax check reported as `%s:%l:%m` (file-mode, not the builtin's /dev/stdin stdin-mode: under uv.spawn zsh cannot reopen /dev/stdin). A #!/bin/zsh shebang makes Neovim assign ft=zsh EVEN for .sh files, so those get the zsh path too. Treesitter: the zsh parser (georgeharker/tree-sitter-zsh) auto-installs on first .zsh open. No LSP exists for zsh today (bashls is sh/bash only) and no formatter (shfmt is POSIX/bash by design); zshdb is the ecosystem debug answer if you ever need breakpoints.",
  Fish = '`fish --no-execute` (nvim-lint builtin) catches unbalanced if/end and option typos on save; fish_indent (ships WITH fish) formats; the fish treesitter parser auto-installs on first .fish open. No established LSP: the community fish-lsp (npm, ndonfris/fish-lsp) exists but is young -- opt-in if you adopt fish, not auto-installed.',
  PowerShell = "powershell_es needs pwsh in $PATH (PSES is a PowerShell app); Mason installs the package but the runtime is the system's; the server itself formats (PSScriptAnalyzer).",
  Solidity = "solidity_ls_nomicfoundation: the Hardhat team's variant, the maintained one (solidity_ls and solidity are the abandoned ones); forge_fmt formats if you have foundry; official treesitter parser.",
  Elixir = 'elixirls via AUR; the Elixir team is merging ElixirLS/NextLS/Lexical into "Expert" (RC March 2026) -- revisit later; .exs runs standalone, .ex lives inside a mix project; heex highlights Phoenix templates.',
  OCaml = 'ocamllsp installs via opam (not pacman); the binary is called ocamllsp; ocaml_interface highlights .mli; for real projects dune rules (dune exec).',
  Assembly = 'asm_lsp is a Rust crate: cargo install asm-lsp; hover documents EVERY instruction (x86/x86_64/ARM/RISC-V); per-project .asm-lsp.toml picks the gas/nasm flavor; asm + nasm parsers (both dialects).',
  Julia = "julials takes 30-60s on the FIRST launch (Julia JIT) -- the following ones are normal; Mason: julia-lsp; runic formats (Runic.jl); the <leader>ri REPL is Julia's natural workflow.",
  Zig = 'zls and zig must have compatible versions (if it does not attach: zls --version vs zig version); zig-out/bin/ is where codelldb looks for the binary; build.zig.zon uses the zig parser (.zon -> filetype zig).',
  Mojo = 'mojo-lsp-server comes from the `mojo` PyPI package via `uv tool install mojo` (to ~/.local/bin, already in $PATH via Section 1; not Mason); mojo_format runs "mojo format"; parser .so compiled by nvim-setup.sh (:TSInstall mojo does not work); Mojo 1.x removed `fn` (everything is def); Python-style comments (#).',
  Kotlin = 'kotlin_language_server (fwcd) is slow indexing huge Gradle projects the first time -- normal; ktlint formats; kotlin-debug-adapter debugs asking for mainClass (MainKt for main.kt); competitest compiles to .jar with -include-runtime.',
  Lean = 'lean.nvim manages the whole server via elan/lake (lspconfig deliberately ships no Lean 4); each project picks its toolchain with lean-toolchain; infoview with <localleader>i; community parser Julian/tree-sitter-lean.',
  Haskell = 'hls (haskell-language-server) via AUR; formatting via ormolu inside hls itself; runghc runs standalone scripts and ghci is the REPL; GHCup would be the next step if you get serious.',
  ['Q#'] = 'Microsoft does NOT distribute its LSP outside the QDK VS Code extension -- no real LSP today; highlighting via the community parser bezpechno/tree-sitter-qsharp; new QDK v2 syntax: top-level statements (no namespace). Execution: dotnet.',
  Swift = 'sourcekit-lsp comes with the toolchain (AUR: paru -S swift-bin); the server itself formats; debugging with codelldb looking for the binary in .build/debug/ ; top-level scripts run with plain swift.',
  Lua = 'lua_ls with the extended workspace only outside your config; stylua formats (server formatting off); osv debugs THIS config live (<leader>dl starts the server, F5 from another instance); luadoc highlights the ---@ annotations.',
  Nim = "nim_langserver (lspconfig's exact key, underscore included); nim pretty/nimpretty format via the server; nim r compiles-and-runs in memory; nim secret is the REPL.",
  SystemVerilog = "svlangserver (imc-trading, npm) for better sequences/assertions support than verible-ls; verible-verilog-format formats; gmlarumbe's systemverilog parser; iverilog/verilator to compile outside Neovim.",
  Scala = 'metals via AUR (paru -S metals -- NOT Mason; coursier/cs no longer needed); nvim-metals exists if you ever want DAP against sbt suites; scalafmt formats (needs .scalafmt.conf in the project to avoid the defaults); add the metavariables you want.',
  Chisel = 'Chisel IS Scala: Chisel .scala files are plain Scala and Metals understands them through build.sbt (chisel3 as a dependency); the generated FIRRTL does not need to be opened; scalafmt works the same. All Scala support applies automatically.',
  Racket = 'racket_langserver installs FROM racket: raco pkg install racket-langserver (after pacman -S racket); no established formatter; raco test runs the suite outside Neovim; #lang at the top of the file rules.',
  MiniZinc = 'No LSP and no established parser today (honesty first); :MznRun solves the buffer with the default solver and dumps to the quickfix; <leader>rr does the same interactively; comments with %.',
  ['ASP (clingo)'] = "ASP = Answer Set Programming (clingo/potassco), NOT VBScript's ASP; syntax via rkaminsk/vim-syntax-clingo (linked from potassco.org, filetype gringo); solve: <leader>rr or :term clingo %; % comments.",
  HCL = "Generic HCL (.hcl for Nomad/Consul/Vault): treesitter hcl parser for highlighting; .tf/.tofu go through tofu_ls (OpenTofu) with conform's tofu_fmt; there is NO LSP for standalone HCL (hashicorp maintains none) -- highlighting + commentstring is what exists.",
  WGSL = "wgsl_analyzer (Mason or cargo) for WebGPU/Bevy shaders; no established formatter (naga/wgpu decide the style); the wgsl parser highlights; they live inside a Rust project: the runner is the parent's cargo run.",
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

-- The matrix gets a real buffer; kept around so running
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
  -- This matrix used to be nvim_echo'ed to the message area:
  -- 39 rows x ~120 columns NEVER fit there -- noice/cmdline truncate
  -- the middle and :messages history dies on every restart, so the list
  -- looked shorter depending on the day ("the languages were there,
  -- now I don't see them"). A real buffer window (same pattern as
  -- :ConfigHealth) cannot lie: all 39 rows, scrollable, q to close.
  local header = string.format('%-14s %-28s %-4s %-14s %-10s %-18s %s', 'Language', 'LSP', 'TS', 'Format', 'DAP', 'Tests', 'Run')
  local lines = {
    'Per-language support (39) -- :LangSupport <name> for details',
    '',
    header,
  }
  for _, row in ipairs(LANGS) do
    table.insert(
      lines,
      string.format('%-14s %-28s %-4s %-14s %-10s %-18s %s', row[1], cell(row[2]), cell(row[3]), cell(row[4]), cell(row[5]), cell(row[6]), cell(row[7]))
    )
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
  -- The matrix is ~120 cols wide: wrap would turn 39 rows into 80+ and
  -- destroy the columns. One row per language; narrow terminals scroll
  -- sideways (zh/zl) instead.
  vim.wo.wrap = false
  vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = matrix_buf, desc = 'Close the LangSupport matrix' })
end, {
  nargs = '?',
  desc = 'Support matrix for the 39 languages (with per-language detail)',
  complete = function()
    local names = {}
    for _, row in ipairs(LANGS) do
      table.insert(names, row[1]:lower())
    end
    return names
  end,
})
