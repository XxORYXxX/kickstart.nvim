-- ============================================================
-- SECTION 15: COMPETITIVE PROGRAMMING -- competitest.nvim
-- Purpose-built for this instead of a generic task runner (overseer.nvim,
-- which I floated first) -- it manages testcases as files, compiles, runs
-- your solution against every one of them, and shows pass/fail + diffs in
-- one UI. Works out of the box for C, C++, Rust, Java, Python.
-- Lazy: loads + sets its keymaps the first time you open one of those.
-- ============================================================

local gh = require('oryx.util').gh

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'cpp', 'rust', 'python', 'java', 'kotlin' },
  once = true,
  desc = 'Load competitest.nvim',
  callback = function()
    -- Depends on nui.nvim, already installed above for noice.nvim.
    vim.pack.add { gh 'xeluxee/competitest.nvim' }
    require('competitest').setup {
      -- Defaults only add `-Wall`. These match what most online judges
      -- (Codeforces included) compile with, so what passes locally is
      -- more likely to pass there too.
      compile_command = {
        c = {
          exec = 'gcc',
          args = { '-std=c17', '-O2', '-Wall', '-Wextra', '-Wshadow', '$(FNAME)', '-o', '$(FNOEXT)' },
        },
        cpp = {
          exec = 'g++',
          args = { '-std=c++17', '-O2', '-Wall', '-Wextra', '-Wshadow', '$(FNAME)', '-o', '$(FNOEXT)' },
        },
        -- Kotlin for competitive programming: kotlinc builds a
        -- self-contained .jar (-include-runtime bundles the Kotlin
        -- Kotlin inside) and java runs it via run_command. Compiles more
        -- slower than C++ -- that is the price of the language, not of this config.
        kotlin = {
          exec = 'kotlinc',
          args = { '-include-runtime', '-d', '$(FNOEXT).jar', '$(FNAME)' },
        },
      },
      run_command = {
        kotlin = { exec = 'java', args = { '-jar', '$(FNOEXT).jar' } },
      },
    }

    vim.keymap.set('n', '<leader>cr', '<cmd>CompetiTest run<cr>', { desc = '[C]ompetiTest [R]un all testcases' })
    vim.keymap.set('n', '<leader>cn', '<cmd>CompetiTest run_no_compile<cr>', { desc = '[C]ompetiTest run without recompiling' })
    vim.keymap.set('n', '<leader>cs', '<cmd>CompetiTest show_ui<cr>', { desc = '[C]ompetiTest re-show last results' })
    vim.keymap.set('n', '<leader>ca', '<cmd>CompetiTest add_testcase<cr>', { desc = '[C]ompetiTest [A]dd testcase' })
    vim.keymap.set('n', '<leader>ce', '<cmd>CompetiTest edit_testcase<cr>', { desc = '[C]ompetiTest [E]dit testcase' })
    vim.keymap.set('n', '<leader>cd', '<cmd>CompetiTest delete_testcase<cr>', { desc = '[C]ompetiTest [D]elete testcase' })
    -- Pulling testcases straight from Codeforces/etc needs the
    -- "Competitive Companion" browser extension talking to `:CompetiTest
    -- receive` -- not set up here since it's a separate browser install,
    -- not an nvim config.
  end,
})
