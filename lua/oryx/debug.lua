-- ============================================================
-- SECTION 7: DEBUGGING & TESTING INFRASTRUCTURE
-- Shared, idempotent lazy-loaders used by every per-language section
-- (Java/Rust/C/C++/Python/Node/Lua...): the first call installs and sets
-- up nvim-dap / neotest, later calls are no-ops.
-- ============================================================
local gh = require('oryx.util').gh

local dap_core_loaded = false
local function ensure_dap_core()
  if dap_core_loaded then return end
  dap_core_loaded = true
  vim.pack.add {
    gh 'mfussenegger/nvim-dap',
    gh 'rcarriga/nvim-dap-ui',
    gh 'nvim-neotest/nvim-nio', -- nvim-dap-ui dependency
    gh 'theHamsta/nvim-dap-virtual-text',
  }
  local dap, dapui = require 'dap', require 'dapui'
  dapui.setup {}
  require('nvim-dap-virtual-text').setup {}
  dap.listeners.after.event_initialized['dapui_config'] = dapui.open
  dap.listeners.before.event_terminated['dapui_config'] = dapui.close
  dap.listeners.before.event_exited['dapui_config'] = dapui.close
  vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: Start/Continue' })
  vim.keymap.set('n', '<F10>', dap.step_over, { desc = 'Debug: Step Over' })
  vim.keymap.set('n', '<F11>', dap.step_into, { desc = 'Debug: Step Into' })
  vim.keymap.set('n', '<F12>', dap.step_out, { desc = 'Debug: Step Out' })
  vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = '[D]ebug Toggle [B]reakpoint' })
  vim.keymap.set('n', '<leader>du', dapui.toggle, { desc = '[D]ebug Toggle [U]I' })
  -- the three session controls that were missing outside
  -- F5-F12: terminate, pause and the REPL (to evaluate expressions and
  -- inspect variables while stopped at a breakpoint).
  vim.keymap.set('n', '<leader>dT', dap.terminate, { desc = '[D]ebug: [T]erminate session' })
  vim.keymap.set('n', '<leader>dp', dap.pause, { desc = '[D]ebug: [P]ause execution' })
  vim.keymap.set('n', '<leader>dr', dap.repl.toggle, { desc = '[D]ebug: toggle [R]EPL' })
end

local neotest_core_loaded = false
local function ensure_neotest_core()
  if neotest_core_loaded then return end
  neotest_core_loaded = true
  -- neotest-python's `dap` option and `<leader>nd` (debug nearest) both
  -- need dap loaded first.
  ensure_dap_core()

  -- [[ Neotest: unified test UI (summary sidebar, inline results, output panel) ]]
  -- All adapters loaded together here, the first time ANY of java/rust/
  -- python/js/ts/c/cpp is opened -- neotest.setup() wants the full adapter
  -- list upfront, it's not built to have adapters appended incrementally
  -- after the fact. Still a big win over the old always-eager version: a
  -- session that never touches a testable file never pays for any of this.
  -- Deps already installed: nvim-nio (dap core, above), plenary.nvim
  -- (telescope), nvim-treesitter parsers.
  -- FixCursorHold.nvim isn't included: it exists to decouple 'updatetime'
  -- from CursorHold, but yours is already set to 250ms (Section 1), so
  -- there's no problem here for it to solve, and it's an archived plugin.
  vim.pack.add {
    gh 'nvim-neotest/neotest',
    gh 'rcasia/neotest-java',
    gh 'rouge8/neotest-rust',
    gh 'fredrikaverpil/neotest-golang',
    gh 'nvim-neotest/neotest-python',
    gh 'nvim-neotest/neotest-jest',
    gh 'marilari88/neotest-vitest',
    gh 'orjangj/neotest-ctest',
  }

  -- Recommended by neotest-ctest's own README: cleans up inline diagnostic
  -- virtual text (collapses newlines/tabs from gtest/CTest failure output
  -- into a single line) without touching your global diagnostic config at
  -- Section 2 -- this only affects the "neotest" namespace specifically.
  vim.diagnostic.config({
    virtual_text = {
      format = function(diagnostic) return (diagnostic.message:gsub('[\r\n\t%s]+', ' ')) end,
    },
  }, vim.api.nvim_create_namespace 'neotest')

  require('neotest').setup {
    adapters = {
      require 'neotest-java' {},
      require 'neotest-rust' {},
      require 'neotest-golang' {},
      require 'neotest-python' {
        -- debugpy is the same one nvim-dap-python sets up, so <leader>nd
        -- (debug nearest test) uses the same adapter/env.
        dap = { justMyCode = false },
      },
      -- Both installed instead of picking one: each only activates in a
      -- project that has its own config file (jest.config.* vs
      -- vitest.config.*), so having both costs nothing and covers your
      -- Node/Express projects either way without guessing which you used.
      require 'neotest-jest' {},
      require 'neotest-vitest' {},
      -- GoogleTest/Catch2/doctest, run through CTest instead of a manually
      -- configured binary path. Needs your CMakeLists.txt to actually
      -- register tests via `gtest_discover_tests()` (or catch_discover_tests
      -- /etc) -- see the cmake-tools.nvim block below.
      require('neotest-ctest').setup {
        dap_adapter = 'codelldb', -- reuses the adapter registered in the Rust/C/C++ block below
      },
    },
  }

  local neotest = require 'neotest'
  vim.keymap.set('n', '<leader>nr', function() neotest.run.run() end, { desc = '[N]eotest [R]un nearest' })
  vim.keymap.set('n', '<leader>nf', function() neotest.run.run(vim.fn.expand '%') end, { desc = '[N]eotest run [F]ile' })
  vim.keymap.set('n', '<leader>nd', function() neotest.run.run { strategy = 'dap' } end, { desc = '[N]eotest [D]ebug nearest' })
  vim.keymap.set('n', '<leader>nS', function() neotest.run.stop() end, { desc = '[N]eotest [S]top' })
  vim.keymap.set('n', '<leader>ns', function() neotest.summary.toggle() end, { desc = '[N]eotest toggle [S]ummary' })
  vim.keymap.set('n', '<leader>no', function() neotest.output.open { enter = true } end, { desc = '[N]eotest show [O]utput' })
  vim.keymap.set('n', '<leader>np', function() neotest.output_panel.toggle() end, { desc = '[N]eotest toggle output [P]anel' })
  -- watch: re-runs the nearest test every time you save --
  -- continuous feedback while you iterate on one specific test.
  vim.keymap.set('n', '<leader>nw', function() neotest.watch.toggle() end, { desc = '[N]eotest [W]atch nearest (re-run on save)' })
  -- One-time per machine: run :NeotestJava setup to let the adapter fetch
  -- its JUnit console launcher jar (it's not Mason-managed).
end

return {
  ensure_dap_core = ensure_dap_core,
  ensure_neotest_core = ensure_neotest_core,
}
