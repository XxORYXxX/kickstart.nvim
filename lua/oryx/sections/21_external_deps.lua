-- ============================================================
-- SECTION 21: SYSTEM DEPENDENCY CHECK -- :CheckExternalDeps
-- Everything above assumes a handful of binaries/libraries that live
-- OUTSIDE Mason's reach -- Mason only manages LSPs/formatters/linters/DAP
-- adapters, never system packages. This doesn't add any new editing
-- capability; it's a single place to verify everything this file has
-- quietly assumed across a very long conversation, instead of you having
-- to hunt back through comments to reconstruct the list.
-- ============================================================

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
    -- `bun add -g` instead of `npm install -g`: same npm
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
    check_bin('mmdc', '@mermaid-js/mermaid-cli (bun)', 'snacks.image -- Mermaid diagram rendering', 'bun add -g @mermaid-js/mermaid-cli'),
    check_bin('clojure-lsp', 'clojure-lsp-bin', 'Clojure LSP', 'paru -S clojure-lsp-bin'),
    check_bin('elixir-ls', 'elixir-ls', 'Elixir LSP', 'paru -S elixir-ls'),
    check_bin('zls', 'zls', 'Zig LSP -- version must roughly match your zig version'), -- official repo
    check_bin('nimlangserver', 'nimlangserver', 'Nim LSP', 'paru -S nimlangserver-git   # or: nimble install nimlangserver'),
    check_bin('vala-language-server', 'vala-language-server', 'Vala LSP', 'paru -S vala-language-server'),
    check_bin('ocamllsp', 'ocaml-lsp-server', 'OCaml LSP', 'opam install ocaml-lsp-server   # NOT pacman, you already have opam'),
    check_bin('haskell-language-server-wrapper', 'haskell-language-server-bin', 'Haskell LSP', 'paru -S haskell-language-server-bin'),
    -- the AUR sonarlint-ls binary is /usr/bin/sonarlint-ls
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
    -- pure JS package, no native builds: `bun add -g`
    -- installs it identically to npm. The binary lives in bun's global
    -- bin dir (~/.bun/bin with pacman's bun; `bun pm -g bin` if you
    -- moved it) -- Section 1 prepends it inside Neovim.
    check_bin('ansible-language-server', '@ansible/ansible-language-server (bun)', 'Ansible LSP', 'bun add -g @ansible/ansible-language-server'),
    check_bin('ansible-lint', 'ansible-lint ([extra])', 'Ansible linting (nvim-lint) -- confirmed in official repos', 'sudo pacman -S ansible-lint'),
    check_bin('asm-lsp', 'asm-lsp', 'Assembly LSP -- a Rust crate, not a pacman/AUR package', 'cargo install asm-lsp'),
    -- ===== Added for the new languages (Sections 6/6B/10/12/13) =====
    check_bin('pwsh', 'powershell', 'PowerShell LSP (powershell_es) + formatting'),
    check_bin('julia', 'julia', 'julials LSP + runic (conform)', 'sudo pacman -S julia'),
    check_bin('sourcekit-lsp', 'swift-bin (AUR)', 'Swift LSP', 'paru -S swift-bin   # Swift is NOT in the official repos'),
    -- mojo: `uv tool install mojo` links mojo-lsp-server into
    -- ~/.local/bin, which Section 1 already prepends to $PATH (Arch
    -- does not add it on its own; uv only suggests it).
    check_bin('mojo-lsp-server', 'mojo (uv tool)', 'Mojo LSP + mojo_format + lldb-dap', 'uv tool install mojo'),
    check_bin('metals', 'metals (AUR)', 'Scala/Chisel LSP', 'paru -S metals'),
    check_bin('ktlint', 'ktlint ([extra])', 'Kotlin formatter (conform)', 'sudo pacman -S ktlint'),
    check_bin('scalafmt', 'scalafmt (AUR)', 'Scala formatter (conform)', 'paru -S scalafmt'),
    check_bin('racket', 'racket', 'Racket LSP (racket-langserver)', 'sudo pacman -S racket   # + raco pkg install racket-langserver'),
    check_bin('swipl', 'swi-prolog', 'Prolog LSP (pack lsp_server)', 'sudo pacman -S swi-prolog   # + swipl -g "pack_install(lsp_server)."'),
    check_bin('elan', 'elan (AUR)', 'Lean 4 toolchain (lean.nvim)', "paru -S elan-bin   # or lean-lang.org's installer"),
    check_bin('latexindent', 'texlive-binextra', 'LaTeX formatter (conform)', 'sudo pacman -S texlive-binextra'),
    check_bin('clingo', 'clingo (PyPI)', 'ASP: solve .lp (:term clingo %)', 'nvim-setup.sh: venv+shim (AUR/uv tool both fail -- no entry points)'),
    check_bin('minizinc', 'minizinc (AUR)', 'MiniZinc: :MznRun', 'paru -S minizinc'),
    check_bin('bqn', 'cbqn (AUR)', 'BQN: run .bqn (:term bqn %)', 'paru -S cbqn'),
    check_bin('verible-verilog-format', 'verible (AUR)', 'SystemVerilog formatter (conform)', 'paru -S verible'),
    check_bin('zig', 'zig', 'Zig: zls + zigfmt + DAP via codelldb', 'sudo pacman -S zig'),
    check_bin('ruff', 'python-ruff (official)', 'ruff LSP (live diagnostics) + conform', 'sudo pacman -S python-ruff   # or: cargo/pip/paru'),
    -- ===== Runner / competitest / LaTeX / lint =====
    check_bin('bun', 'bun ([extra])', 'TS/JSX runner + global JS installs (bun add -g)', 'sudo pacman -S bun'),
    check_bin('kotlin', 'kotlin ([extra])', 'Kotlin: runner + competitest (kotlinc included)', 'sudo pacman -S kotlin'),
    check_bin('scala', 'scala (AUR)', 'Scala: runner + REPL', 'paru -S scala'),
    check_bin('swift', 'swift-bin (AUR)', 'Swift: runner + REPL + codelldb', 'paru -S swift-bin'),
    check_bin('java', 'jdk17-openjdk', 'Java: jdtls + single-file runner', 'sudo pacman -S jdk17-openjdk'),
    check_bin(
      'zathura',
      'zathura + zathura-pdf-mupdf',
      'LaTeX: :TexlabForward (synctex)',
      "sudo pacman -S zathura zathura-pdf-mupdf   # without the PDF plugin it won't open .pdf"
    ),
    check_bin('markdownlint-cli2', 'markdownlint-cli2 ([extra])', 'Markdown linting (nvim-lint)', 'sudo pacman -S markdownlint-cli2'),
    -- ===== Section 18 linters =====
    check_bin('selene', 'selene ([extra])', 'Lua linting (nvim-lint)', 'sudo pacman -S selene'),
    check_bin('hlint', 'hlint ([extra])', 'Haskell linting (nvim-lint)', 'sudo pacman -S hlint'),
    check_bin('swiftlint', 'swiftlint (AUR)', 'Swift linting (nvim-lint)', 'paru -S swiftlint'),
    -- solhint via bun: binary in bun's global bin dir
    -- (~/.bun/bin with pacman; Section 1 prepends it).
    check_bin('solhint', 'solhint (bun)', 'Solidity linting (nvim-lint)', 'bun add -g solhint'),
    check_bin('sqlfluff', 'sqlfluff ([extra])', 'SQL linting (nvim-lint)', 'sudo pacman -S sqlfluff'),
    check_bin('chktex', 'texlive-binextra', 'LaTeX linting (nvim-lint, chktex)', 'sudo pacman -S texlive-binextra   # same package as latexindent'),
  }
  -- gtest isn't a binary, it's a library -- check for the header instead.
  local gtest_ok = vim.uv.fs_stat '/usr/include/gtest/gtest.h' ~= nil
  table.insert(checks, {
    ok = gtest_ok,
    name = 'gtest',
    pkg = 'gtest',
    why = 'GoogleTest via neotest-ctest',
    install_cmd = 'sudo pacman -S gtest',
  })

  -- credo and sonarlint are not simple binary checks:
  -- credo runs as `mix credo` (mix archive = no own binary) and
  -- sonarlint exists as sonarlint-ls (AUR) or sonarlint-language-server
  -- (Mason/official zip). Both check_bin binaries were marked x ALWAYS
  -- even when properly installed (your report).
  table.insert(checks, {
    ok = vim.fn.executable 'mix' == 1 and (#vim.fn.glob(vim.fn.expand '~' .. '/.mix/archives/credo*', false, true) > 0 or vim.fn.executable 'credo' == 1),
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
    local mark = c.ok and '✓ ' or '✗ '
    local line = string.format('%s%-14s %s', mark, c.name, c.why)
    if not c.ok then line = line .. '  ->  ' .. c.install_cmd end
    table.insert(chunks, { line .. '\n', c.ok and 'DiagnosticOk' or 'DiagnosticError' })
  end
  vim.api.nvim_echo(chunks, true, {})
end, { desc = 'Check external (non-Mason) binaries/libraries this config assumes' })
