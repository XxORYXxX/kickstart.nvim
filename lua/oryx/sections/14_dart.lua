-- ============================================================
-- SECTION 14: DART / FLUTTER -- flutter-tools.nvim
-- Configures dartls itself (see the note in Section 6's `servers` table --
-- this is why dartls isn't in there anymore). Lazy: loads the first time
-- you open a .dart file.
-- ============================================================

local gh = require('oryx.util').gh
local ensure_dap_core = require('oryx.debug').ensure_dap_core

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'dart',
  once = true,
  desc = 'Load flutter-tools.nvim',
  callback = function()
    -- Needed for the debugger integration below.
    ensure_dap_core()
    vim.pack.add { gh 'nvim-flutter/flutter-tools.nvim' }
    require('flutter-tools').setup {
      -- No dressing.nvim dependency needed for the device/emulator
      -- picker -- telescope-ui-select.nvim (Section 5) already
      -- overrides vim.ui.select, so it gets used automatically.
      debugger = {
        enabled = true,
        run_via_dap = true, -- routes `:FlutterRun`/`:FlutterDebug` through the same nvim-dap/dapui you already use everywhere else
      },
    }
    -- :FlutterRun, :FlutterDebug, :FlutterDevices, :FlutterEmulators,
    -- :FlutterReload -- the plugin's own commands are short enough that
    -- I didn't wrap them in extra <leader> keymaps; add some yourself
    -- if you end up wanting them.
  end,
})
