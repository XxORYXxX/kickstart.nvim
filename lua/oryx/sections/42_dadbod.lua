-- ============================================================
-- SECTION 42: INTERACTIVE SQL -- vim-dadbod + dadbod-ui
-- SQL was the only language in your list that was "look only": sqlls
-- syntax and sql_formatter tidies it (Sections 6/10), but RUNNING meant
-- a terminal. dadbod runs the buffer's query against the database
-- and shows the result in its own tab; dadbod-ui, as you saw:
-- connection drawer, inline editing of results, history.
--
--   :DBUI          open the interface (left drawer)
--   :DBUIToggle    show/hide
--   In a query buffer: WRITING the file (:w) RUNS it.
--   <Plug>(DBUI_JumpToForeignKey) jumps from a result to its parent
--   row (mapped by default in the results).
--
-- Connections (any of the three):
--   1. :DBUIAddConnection   -- typed, stays saved (save_connection)
--   2. g:dbs                -- in this file, e.g.
--        vim.g.dbs = { dev = 'mysql://user:pass@localhost:3306/robot' }
--   3. $DBUI_URL / $DATABASE_URL in the project's environment
-- The adapter uses the engine's CLI CLIENT: mysql/mariadb, psql, sqlite3
-- -- whichever binary you have (CheckExternalDeps warns below).
-- ============================================================

local gh = require('oryx.util').gh

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'sql',
  once = true,
  desc = 'Load vim-dadbod + dadbod-ui',
  callback = function()
    -- The drawer's icons come from nerd fonts (this config already
    -- assumes you have them, Section 1); with 1 it uses them, with 0
    vim.g.db_ui_use_nerd_fonts = vim.g.have_nerd_font and 1 or 0
    -- Saves the connections added with :DBUIAddConnection so you do
    -- not re-type them every session (they live in stdpath(data),
    -- outside the repo -- credentials NEVER inside the config).
    vim.g.db_ui_save_connection = 1
    vim.pack.add { gh 'tpope/vim-dadbod', gh 'kristijanhusak/vim-dadbod-ui' }
    -- No setup() to call: dadbod-ui activates through its commands
    -- (:DBUI and family) using the g: above. Zero keymaps: the
    -- commands are short and the UI brings its own inside.
  end,
})
