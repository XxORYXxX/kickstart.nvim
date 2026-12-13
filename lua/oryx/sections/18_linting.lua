-- ============================================================
-- SECTION 18: LINTING -- shellcheck (bash), hadolint (Dockerfile), checkstyle+pmd (Java), golangci-lint+staticcheck (Go), ansible-lint (Ansible)
-- LSP diagnostics already cover a lot of this (clangd, eslint, ts_ls,
-- rust_analyzer+clippy, sonarlint, etc), but these seven were confirmed
-- installed in your real package list and never wired to anything --
-- found on the second, more thorough pass through that list after you
-- asked whether I'd actually been complete about it (I hadn't).
-- ============================================================

local gh = require('oryx.util').gh

vim.api.nvim_create_autocmd('FileType', {
  pattern = {
    'sh',
    'dockerfile',
    'java',
    'go',
    'yaml',
    'yaml.ansible',
    'markdown',
    -- filetypes with new linters:
    'lua',
    'haskell',
    'swift',
    'solidity',
    'elixir',
    'sql',
    'kotlin',
    'tex',
    -- the shell dialects shellcheck does NOT speak:
    'zsh',
    'fish',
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

    -- shellcheck: a buffer with neither a shebang (line 1) nor an
    -- in-file `# shellcheck shell=...` directive leaves shellcheck
    -- without a dialect, and it reports only SC2148 ("Tips depend on
    -- target shell and yours is unknown") -- an error with no linting
    -- behind it. Assuming bash for such buffers unlocks the real bash
    -- ruleset, the right default for shebang-less snippets and sourced
    -- rc files. nvim-lint resolves a function-valued linter entry on
    -- every try_lint() call, in the linted buffer's context -- the
    -- supported way to make the invocation buffer-dependent. The flag
    -- is never passed unconditionally: --shell overrides BOTH the
    -- shebang and in-file directives (a #!/bin/sh script with a
    -- here-string loses its POSIX warning when it is forced), so it
    -- is injected only when the buffer offers neither source of
    -- dialect information.
    local builtin_shellcheck = lint.linters['shellcheck'] -- forces the lazy module load
    lint.linters['shellcheck'] = function()
      local linter = vim.tbl_extend('force', {}, builtin_shellcheck)
      local first = (vim.api.nvim_buf_get_lines(0, 0, 1, false))[1] or ''
      if first:sub(1, 2) == '#!' then
        return linter -- shebang: shellcheck derives the dialect itself
      end
      for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
        if line:match '^%s*#%s*shellcheck[%s=]' and line:find 'shell%s*=' then
          return linter -- in-file directive: respected, not overridden
        end
      end
      linter.args = vim.list_extend({ '--shell=bash' }, linter.args or {})
      return linter
    end

    -- The BUILTIN zsh linter feeds the buffer through stdin
    -- with `/dev/stdin` as the script argument -- but zsh cannot REOPEN
    -- /dev/stdin as a file when fd 0 is a libuv pipe: under nvim-lint's
    -- uv.spawn it dies with "can't open input file: /dev/stdin" (exit
    -- 127, ZERO diagnostics -- verified: nvim 0.12.5 + zsh 5.9; a bash
    -- pipe or a python pipe works, libuv's nonblocking pipe does not).
    -- Redefining it file-mode -- exactly the design the builtin FISH
    -- linter already uses (stdin=false, append_fname defaults to true
    -- so nvim-lint appends the buffer's path itself) -- works under
    -- uv.spawn AND keeps the real path in the message
    -- ("/path/x.zsh:3: parse error near ...") instead of /dev/stdin.
    -- The parser/errorformat is copied from the builtin, not reinvented.
    local builtin_zsh = lint.linters['zsh'] -- forces the lazy module load
    lint.linters['zsh'] = function()
      local linter = vim.tbl_extend('force', {}, builtin_zsh)
      linter.stdin = false
      linter.args = { '--no-exec', '--no-rcs', '--no-globalrcs' }
      return linter
    end

    lint.linters_by_ft = {
      sh = { 'shellcheck' }, -- Neovim's default filetype for both #!/bin/sh and #!/bin/bash scripts
      -- The OTHER shell dialects, each with its own native
      -- syntax checker. shellcheck only understands sh/dash/bash/ksh:
      -- pointed at zsh/fish sources it either guesses wrong or just
      -- reports SC1071 ("shellcheck does not support zsh"). The right
      -- tool per dialect, both nvim-lint BUILTINS (verified against the
      -- real binaries: zsh 5.9, fish 4.0.2):
      --   zsh  -> `zsh --no-exec --no-rcs --no-globalrcs <file>` (the
      --           builtin's stdin design is overridden to file-mode
      --           above: under uv.spawn zsh cannot reopen /dev/stdin).
      --           Pure syntax check; errors come out as `%s:%l:%m`
      --           ("file:line: parse error near ..."). --no-rcs/
      --           --no-globalrcs matter: without them YOUR interactive
      --           zsh config could change the parse options of the
      --           linted script.
      --   fish -> `fish --no-execute <file>` (catches unbalanced
      --           if/end, unknown options, ...) as
      --           "file.fish (line N): message" + a caret line.
      -- Nushell is deliberately NOT here: its LSP (nu --lsp, Section 6)
      -- already publishes parse diagnostics by itself (verified with nu
      -- 0.115.1: lnum/col/severity/message on save) -- a second linter
      -- would just double-report the same parse errors.
      -- Both entries are guarded: the linter IS the shell itself, so
      -- machines without that dialect degrade silently, exactly like
      -- selene/hlint/chktex above.
      zsh = vim.fn.executable 'zsh' == 1 and { 'zsh' } or nil,
      fish = vim.fn.executable 'fish' == 1 and { 'fish' } or nil,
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
      -- Markdown: markdownlint-cli2 (official [extra];
      -- the 'markdownlint' linter is already overridden above to point
      -- Guard by executable so "command not found" is not spat out on
      -- machines without it -- nvim-lint would raise the warning on every save.
      markdown = vim.fn.executable 'markdownlint-cli2' == 1 and { 'markdownlint' } or nil,
      -- The languages that were missing, all guarded by
      -- executable() -- nvim-lint only complains about a listed linter
      -- whose binary does NOT exist; with the guard, machines without
      -- the tool degrade silently, same as markdownlint.
      -- Detailed installs in :CheckExternalDeps .
      lua = vim.fn.executable 'selene' == 1 and { 'selene' } or nil, -- Lua style (this very file)
      haskell = vim.fn.executable 'hlint' == 1 and { 'hlint' } or nil, -- idiomatic suggestions
      swift = vim.fn.executable 'swiftlint' == 1 and { 'swiftlint' } or nil,
      solidity = vim.fn.executable 'solhint' == 1 and { 'solhint' } or nil,
      -- credo installed with `mix archive.install hex credo`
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
      kotlin = vim.fn.executable 'ktlint' == 1 and { 'ktlint' } or nil,
      tex = vim.fn.executable 'chktex' == 1 and { 'chktex' } or nil, -- ships with texlive
    }
    vim.api.nvim_create_autocmd({ 'BufWritePost', 'InsertLeave' }, {
      desc = 'Run linters (nvim-lint)',
      callback = function() lint.try_lint() end,
    })
    lint.try_lint() -- catch the buffer that triggered this load too
  end,
})
