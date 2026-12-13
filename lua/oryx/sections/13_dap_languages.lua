-- ============================================================
-- SECTION 13: DEBUGGING -- RUST/C/C++/ZIG (codelldb), GO (delve), PYTHON (debugpy), NODE+CHROME (js-debug-adapter)
-- All lazy-load on their relevant FileType now (ensure_dap_core is the same
-- idempotent helper the Java block uses, defined before Section 6).
-- <F5>/<F10>/<F11>/<F12>/<leader>db/<leader>du work identically once
-- loaded -- no new keymaps needed here, same as before.
-- ============================================================

local gh = require('oryx.util').gh
local ensure_dap_core = require('oryx.debug').ensure_dap_core
local ensure_neotest_core = require('oryx.debug').ensure_neotest_core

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
        function(config) require('mason-nvim-dap').default_setup(config) end,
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
        program = function() return vim.fn.input('Binary path: ', vim.fn.getcwd() .. '/zig-out/bin/', 'file') end,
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
    require('dap-python').setup(vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'packages', 'debugpy', 'venv', 'bin', 'python'))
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
          vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'packages', 'js-debug-adapter', 'js-debug', 'src', 'dapDebugServer.js'),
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
