-- ============================================================
-- SECTION 10: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================

local gh = require('oryx.util').gh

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
  -- fish_indent ships WITH fish itself (same package, zero
  -- extra installs): reindents + normalizes a .fish buffer through stdin.
  -- Guarded like the linters: no fish on the machine -> no entry, and
  -- format-on-save skips fish buffers silently instead of erroring.
  -- zsh has NO formatter on purpose: shfmt deliberately supports
  -- sh/bash/POSIX only (its own docs), and pretty-printers for zsh
  -- do not exist in the ecosystem -- the zsh -n lint is what there is.
  fish = vim.fn.executable 'fish_indent' == 1 and { 'fish_indent' } or nil,
  -- No entry for java/cs: jdtls and roslyn both implement
  -- textDocument/formatting, so lsp_format = 'fallback' below already
  -- formats them without needing a separate CLI tool.
}

require('conform').setup {
  notify_on_error = false,
  -- vim.g.disable_autoformat turns format-on-save off on
  -- the fly with <leader>uf (Section 30), without editing this table or
  -- opening a dialog mid-save.
  format_on_save = function(bufnr)
    if vim.g.disable_autoformat then return nil end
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

vim.keymap.set({ 'n', 'v' }, '<leader>f', function() require('conform').format { async = true } end, { desc = '[F]ormat buffer' })
