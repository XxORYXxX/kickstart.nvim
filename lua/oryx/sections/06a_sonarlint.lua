-- ============================================================
-- SonarLint: multi-language static analysis on top of the LSPs
-- ============================================================

local gh = require('oryx.util').gh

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
-- Binary name: the cmd used to be 'sonarlint-language-server', which is the name of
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
--
-- One more quirk handled elsewhere: during project autobinding the
-- server sends the workspace folder as a bare path (no file:// scheme)
-- in its listFilesInFolder request. The URI tolerance shim at the top
-- of this section upgrades those before vim.uri sees them -- without
-- it, every unbound Java project shows a red "Parse failed ... URI must
-- contain a scheme" notification on open.
local sonarlint_bin = vim.fn.executable 'sonarlint-ls' == 1 and 'sonarlint-ls'
  or (vim.fn.executable 'sonarlint-language-server' == 1 and 'sonarlint-language-server')
if sonarlint_bin then
  vim.pack.add { { src = 'https://gitlab.com/schrieveslaach/sonarlint.nvim' } }
  local sonarlint_analyzers = vim.fn.glob('/usr/share/java/sonarlint-ls/analyzers/*.jar', true, true)
  if #sonarlint_analyzers == 0 then
    sonarlint_analyzers = vim.fn.glob(vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'share', 'sonarlint-analyzers', '*.jar'), true, true)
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

  -- The C/C++ analyzer asks for a compilation database, and the plugin
  -- answers with an ERROR notification whenever there is none (any loose
  -- .c file, any project without CMake). clangd already covers those
  -- files, so without compile_commands.json just skip the request quietly.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('oryx-sonarlint-cfamily', { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not client or client.name ~= 'sonarlint.nvim' or client._oryx_cfamily_wrapped then return end
      client._oryx_cfamily_wrapped = true
      local method = 'sonarlint/needCompilationDatabase'
      local original = client.handlers[method]
      client.handlers[method] = function(err, result, ctx, cfg)
        local bufname = vim.api.nvim_buf_get_name(0)
        if #vim.fs.find('compile_commands.json', { upward = true, path = vim.fs.dirname(bufname) }) == 0 then return end
        return original(err, result, ctx, cfg)
      end
    end,
  })
end
