-- ============================================================
-- SECTION 8: JAVA -- nvim-jdtls
-- ============================================================

local gh = require('oryx.util').gh
local ensure_dap_core = require('oryx.debug').ensure_dap_core
local ensure_neotest_core = require('oryx.debug').ensure_neotest_core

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
    if not root_dir then return end
    local project_name = vim.fn.fnamemodify(root_dir, ':p:h:t')
    local workspace_dir = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'java-workspaces', project_name)

    -- Debug + test server bundles. Both dirs are empty (glob just returns
    -- {}) until Mason finishes installing java-debug-adapter/java-test,
    -- so this degrades gracefully on a fresh install instead of erroring.
    local bundles = {}
    vim.list_extend(bundles, vim.fn.glob(jdebug_dir .. '/extension/server/com.microsoft.java.debug.plugin-*.jar', true, true))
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
        local map = function(keys, func, desc) vim.keymap.set('n', keys, func, { buffer = bufnr, desc = 'Java: ' .. desc }) end
        map('<leader>jo', require('jdtls').organize_imports, 'Organize Imports')
        map('<leader>jv', require('jdtls').extract_variable, 'Extract Variable')
        map('<leader>jc', require('jdtls').extract_constant, 'Extract Constant')
        map('<leader>jt', require('jdtls').test_class, 'Test Class')
        map('<leader>jn', require('jdtls').test_nearest_method, 'Test Nearest Method')
        vim.keymap.set('v', '<leader>jm', function() require('jdtls').extract_method(true) end, { buffer = bufnr, desc = 'Java: Extract Method' })
      end,
    }
  end,
})
