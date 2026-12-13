-- ============================================================
-- SECTION 29: DAP EXTRA -- Bash (bashdb), Kotlin, C# (netcoredbg), Swift
-- The previous round left debugging covered for Rust/C/C++/Zig
-- (codelldb), Go (delve), Python (debugpy), Node/Chrome (js-debug), Java
-- (jdtls bundles), Dart (flutter-tools) and Lua (osv). This round completes
-- the picture with the four missing from your list.
--
-- Identical pattern to the Zig block in Section 13: FileType -> once ->
-- ensure_dap_core() (idempotent) + mason-nvim-dap with ITS list of
-- ensure_installed. Calling mason-nvim-dap.setup several times is safe:
-- the install check skips what is already installed and the handlers are
-- the same function -- what it does do is process the union of the lists.
-- ============================================================

local gh = require('oryx.util').gh
local ensure_dap_core = require('oryx.debug').ensure_dap_core

-- [[ Bash via bash-debug-adapter ]]
-- mason-nvim-dap maps the package to a 'bashdb' adapter WITH a complete
-- configuration included (bashdbdbg/lib paths resolved against Mason's
-- dir) -- unlike kotlin, nothing is needed by hand here.
-- Needs 'bashdb' in $PATH (it comes in the bin package (AUR) or with
-- the repo's bashdb; the adapter itself warns if it cannot find it).
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'sh',
  once = true,
  desc = 'Load the bash-debug-adapter DAP for sh/bash scripts',
  callback = function()
    ensure_dap_core()
    vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
    require('mason-nvim-dap').setup {
      ensure_installed = { 'bash-debug-adapter' },
      automatic_installation = true,
      handlers = {
        function(config) require('mason-nvim-dap').default_setup(config) end,
      },
    }
  end,
})

-- [[ Kotlin via kotlin-debug-adapter ]]
-- JetBrains' adapter (kotlin-debug-adapter in Mason). Its launch asks
-- for mainClass and projectRoot; mainClass is asked once per debug
-- session (MainKt for a top-level main.kt file -- kotlinc generates
-- that class by convention).
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'kotlin',
  once = true,
  desc = 'Load kotlin-debug-adapter DAP + manual launch config',
  callback = function()
    ensure_dap_core()
    vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
    require('mason-nvim-dap').setup {
      ensure_installed = { 'kotlin-debug-adapter' },
      automatic_installation = true,
      handlers = {
        function(config) require('mason-nvim-dap').default_setup(config) end,
      },
    }
    -- The configuration is registered by hand too: if mason-nvim-dap
    -- already created one, this overrides it with the version that asks
    -- mainClass (idempotent, no duplicates -- dap.configurations is a
    -- table per filetype; assigning replaces).
    local dap = require 'dap'
    dap.configurations.kotlin = {
      {
        type = 'kotlin',
        request = 'launch',
        name = 'Kotlin: lanzar (pedir mainClass)',
        mainClass = function() return vim.fn.input 'mainClass a lanzar (ej. MainKt): ' end,
        projectRoot = '${workspaceFolder}',
      },
    }
  end,
})

-- [[ C# via netcoredbg ]]
-- netcoredbg (Samsung) speaks vscode-csharp's protocol over .NET:
-- mason-nvim-dap registers it as the 'coreclr' adapter with configuration
-- for cs/fs. Requires dotnet-sdk (already in :CheckExternalDeps) and
-- building before debugging: `dotnet build` (the binary lands in
-- bin/Debug/...). The manual config below asks for the .dll/.exe path
-- just like the Zig block asks for the binary -- consistent across sections.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'cs',
  once = true,
  desc = 'Load the netcoredbg DAP for C# (alongside roslyn.nvim)',
  callback = function()
    ensure_dap_core()
    vim.pack.add { gh 'jay-babu/mason-nvim-dap.nvim' }
    require('mason-nvim-dap').setup {
      ensure_installed = { 'netcoredbg' },
      automatic_installation = true,
      handlers = {
        function(config) require('mason-nvim-dap').default_setup(config) end,
      },
    }
    local dap = require 'dap'
    dap.configurations.cs = {
      {
        type = 'coreclr',
        request = 'launch',
        name = 'C#: lanzar (pedir .dll/.exe)',
        program = function() return vim.fn.input('Binary path: ', vim.fn.getcwd() .. '/bin/Debug/', 'file') end,
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
      },
    }
  end,
})

-- [[ Swift via codelldb ]]
-- sourcekit-lsp (Section 6) is NOT a debug adapter even though it
-- comes in the same toolchain: debugging Swift is done with LLDB, i.e.
-- codelldb again (already installed by the Rust/C/C++/Zig block of Section 13).
-- `swift build` leaves the binary in .build/debug/ with DWARF symbols.
-- Same as there: F5 and it asks for the path.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'swift',
  once = true,
  desc = 'Load the codelldb DAP for Swift',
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
    local dap = require 'dap'
    dap.configurations.swift = {
      {
        type = 'codelldb',
        request = 'launch',
        name = 'Swift: lanzar binario',
        program = function() return vim.fn.input('Binary path: ', vim.fn.getcwd() .. '/.build/debug/', 'file') end,
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
      },
    }
  end,
})

-- Debugging status per language after this section (the 39 of your
-- list): Rust C C++ Zig Swift (codelldb) / Go (delve) / Python (debugpy)
-- / JS TS (pwa-node, Chrome via pwa-chrome) / Java (jdtls) / Dart
-- (flutter-tools) / Bash (bashdb) / Kotlin (kotlin-debug-adapter) /
-- C# (netcoredbg) / Lua (osv). Without a settled adapter today: Mojo, Lean,
-- Julia, Haskell, Elixir, OCaml, Nim, Scala (the first four have very
-- green community DAP stories, too green to wire blindly; Metals can
-- launch its own DAP if you ever ask for it).
