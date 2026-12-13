-- ============================================================
-- SECTION 9: CMAKE -- cmake-tools.nvim
-- ============================================================

local gh = require('oryx.util').gh

-- [[ cmake-tools.nvim: configure/build/run/debug CMake projects ]]
-- neotest-ctest's own README calls this "highly recommended as a
-- companion plugin" because neotest-ctest only RUNS tests through CTest,
-- it doesn't compile anything. Without this (or doing it by hand on the
-- command line), there's nothing for neotest-ctest to actually run.
-- Lazy: loads the first time you open a .c/.cpp file, not on every start.
local cmake_tools_loaded = false
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'cpp' },
  once = true,
  desc = 'Load cmake-tools.nvim',
  callback = function()
    if cmake_tools_loaded then return end
    cmake_tools_loaded = true
    -- Depends on plenary.nvim, already installed above for telescope.
    vim.pack.add { gh 'Civitasv/cmake-tools.nvim' }
    require('cmake-tools').setup {
      cmake_generate_options = { '-DCMAKE_EXPORT_COMPILE_COMMANDS=1' },
      -- Symlinks compile_commands.json to the project root -- this is
      -- also exactly what clangd (Section 6) looks for, so configuring
      -- through here instead of by hand also improves clangd's accuracy
      -- for free.
      cmake_soft_link_compile_commands = true,
      cmake_regenerate_on_save = true, -- re-run CMake automatically when CMakeLists.txt changes
    }

    vim.keymap.set('n', '<leader>mg', '<cmd>CMakeGenerate<cr>', { desc = 'CMake: [G]enerate/configure' })
    vim.keymap.set('n', '<leader>mb', '<cmd>CMakeBuild<cr>', { desc = 'CMake: [B]uild' })
    vim.keymap.set('n', '<leader>mr', '<cmd>CMakeRun<cr>', { desc = 'CMake: [R]un target' })
    vim.keymap.set('n', '<leader>md', '<cmd>CMakeDebug<cr>', { desc = 'CMake: [D]ebug target' })
    vim.keymap.set('n', '<leader>mt', '<cmd>CMakeSelectBuildType<cr>', { desc = 'CMake: select build [T]ype' })
    vim.keymap.set('n', '<leader>ml', '<cmd>CMakeSelectLaunchTarget<cr>', { desc = 'CMake: select [L]aunch target' })
    -- NOTE: :CMakeDebug's own DAP integration should already default to
    -- codelldb, same as everything else here. If it doesn't pick it up
    -- automatically on your machine, `:help cmake-tools` documents the
    -- exact option name for pinning it -- I didn't find that confirmed in
    -- the current README, so I'm not guessing at the key name here.
  end,
})
