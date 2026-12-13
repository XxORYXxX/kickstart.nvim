-- ============================================================
-- SECTION 38: HARPOON -- the 4-6 files you REALLY work on
-- The problem it solves is not "finding files" (telescope does that):
-- it is the LOOP. With 39 languages and several projects, you spend
-- the day bouncing between the same 4 files (main.rs, mod.rs, test.rs,
-- README) and <leader><leader> + typing the name every time is friction
-- adding up. Harpoon marks them and gives them direct keys.
--
--   <leader>aa   adds the current file to the list
--   <leader>am   marked-files menu (reorder with the menu's keys,
--                 delete with dd, save and jump with <CR>)
--   <leader>a1-4  jumps straight to file 1..4
--   <leader>ap / <leader>an   previous / next marked file
--
-- The menu uses harpoon's own UI (fast, no dependencies) and not the
-- telescope extension: the one in the README is example code to assemble
-- by hand (~30 lines) and adds nothing here.
-- ============================================================

local gh = require('oryx.util').gh

-- IMPORTANT: branch harpoon2 -- this file's API is v2's
-- (harpoon:list()/harpoon:ui:...). The master branch is the old v1
-- with an incompatible API (harpoon.term, mark.add_file...).
vim.pack.add { { src = gh 'ThePrimeagen/harpoon', version = 'harpoon2' } }

local harpoon = require 'harpoon'
harpoon:setup()

vim.keymap.set('n', '<leader>aa', function() harpoon:list():add() end, { desc = '[A]dd file to [A]rpoon' })

vim.keymap.set('n', '<leader>am', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = '[A]rpoon: [M]enu of marked files' })

-- Direct 1-4: harpoon's reason to exist. With leader (not the README's
-- <C-e>) so it does not step on the one-line scroll of <C-e>.
for i = 1, 4 do
  vim.keymap.set('n', string.format('<leader>a%d', i), function() harpoon:list():select(i) end, { desc = ('[A]rpoon: jump to marked file %d'):format(i) })
end

vim.keymap.set('n', '<leader>an', function() harpoon:list():next() end, { desc = '[A]rpoon: next marked file' })

vim.keymap.set('n', '<leader>ap', function() harpoon:list():prev() end, { desc = '[A]rpoon: previous marked file' })

-- The list is per project (the .git/workspace root) automatically:
-- there is nothing to configure for the robot to have its marked files
-- and CheatHub its own. It persists across sessions in stdpath(data).
