-- ============================================================
-- SECTION 43: QoL -- sane indents, missing pickers,
-- :Rename, closing other buffers and neotest-to-the-failure
-- Deliberately jumbled: everything here is 5-25 line pieces that do
-- not deserve their own section, but together you notice them daily.
-- ============================================================

local gh = require('oryx.util').gh

-- ============ Default indenting for NEW files ============
-- kickstart never pinned a global shiftwidth, and Vim's default is 8:
-- a new file in a filetype without treesitter-indent was born with
-- 8-column indents. guess-indent (Section 4) corrects when OPENING
-- existing files (reading their real indentation); these values cover
-- the "freshly created file" case until your own decides otherwise
-- (and the project's editorconfig overrides both, if present).
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
-- Cap the completion menu height at 10 lines: without this a noisy
-- source (blink's buffer source in large files) can eat half the
-- screen. 10 is the de facto standard of IDEs.
vim.o.pumheight = 10

-- Per-filetype exceptions guess-indent CANNOT guess (an empty
-- Makefile "has" no indentation to read, but it truly REQUIRES tabs;
-- your CI/Ansible/Helm YAML uses 2 by convention).
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('lang-opts', { clear = true }),
  desc = 'Per-language local options (indent exceptions)',
  callback = function(ev)
    -- ev.match brings the filetype exactly as it fires ('yaml.ansible'
    -- arrives COMPOUND, not as 'yaml' -- the whole family must be handled).
    local ft = ev.match
    local two = { yaml = true, json = true, terraform = true, hcl = true, helm = true }
    if two[ft] or ft:sub(1, 5) == 'yaml.' then
      vim.bo[ev.buf].shiftwidth = 2
      vim.bo[ev.buf].tabstop = 2
      vim.bo[ev.buf].softtabstop = 2
    elseif ev.match == 'make' then
      vim.bo[ev.buf].expandtab = false -- Make exige TABs literales
    end
  end,
})

-- No automatic comment-leader when pressing o/O: 'formatoptions' comes
-- with 'o' enabled, mid-code typing inserts a '// ' that has to be
-- deleted. 'r' is kept (leader on Enter inside a comment), which IS
-- what one expects when writing multi-line comments.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('no-auto-comment-o', { clear = true }),
  desc = 'Remove the auto comment-leader on o/O',
  callback = function() vim.opt_local.formatoptions:remove 'o' end,
})

-- ============ <leader>bo: close the OTHER buffers ============
-- <leader>bd's brother (Section 17): closes everything EXCEPT the
-- current one, respecting windows just like it (Snacks.bufdelete with
-- filter -- API verified against its source).
vim.keymap.set('n', '<leader>bo', function()
  local current = vim.api.nvim_get_current_buf()
  Snacks.bufdelete {
    filter = function(b) return b ~= current end,
  }
end, { desc = '[B]uffer: close the [O]thers (keep only this one)' })

-- ============ Centered searches ============
-- n/N leave the match centered on screen (zz) without touching the
-- jumplist's content (zzv also preserves the column). If you prefer
-- the dry jump: delete these two lines.
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search match (centered)' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous search match (centered)' })

-- ============ neotest: jump to the failure ============
-- The full TDD loop without touching the summary: run <leader>nr,
-- and with <leader>nj you land DIRECTLY on the next failing test's
-- line (with the output floating in <leader>no if you want to see it).
vim.keymap.set('n', '<leader>nj', function() require('neotest').jump.next { status = 'failed' } end, { desc = '[N]eotest: jump to the next failed test' })
vim.keymap.set('n', '<leader>nk', function() require('neotest').jump.prev { status = 'failed' } end, { desc = '[N]eotest: jump to the previous failed test' })
-- (they need neotest loaded: if pressed before opening a testable
-- file, the require fails cleanly with an nvim message -- not pretty
-- but harmless; :h neotest.jump for the options)

-- ============ :Rename -- rename the current file ============
-- The classic "save as" flow Neovim never shipped: it renames the
-- file on disk, reopens the new buffer and drops the old one from the
-- listing. Optional argument: ':Rename main2.rs' (relative to the same
-- directory); without an argument it asks, pre-filled with the current name.
vim.api.nvim_create_user_command('Rename', function(opts)
  local old = vim.api.nvim_buf_get_name(0)
  if old == '' then
    vim.notify('Rename: buffer has no file on disk yet', vim.log.levels.WARN)
    return
  end
  local dir = vim.fn.fnamemodify(old, ':h')
  local name = opts.args ~= '' and opts.args or vim.fn.input('New name: ', vim.fn.fnamemodify(old, ':t'))
  if name == '' or name == vim.fn.fnamemodify(old, ':t') then return end
  local target = vim.fs.joinpath(dir, name)
  local ok, err = pcall(vim.fn.rename, old, target)
  if not ok then
    vim.notify('Rename failed: ' .. tostring(err), vim.log.levels.ERROR)
    return
  end
  local oldbuf = vim.api.nvim_get_current_buf()
  vim.cmd.edit(target)
  if vim.api.nvim_buf_is_valid(oldbuf) then vim.api.nvim_buf_delete(oldbuf, { force = true }) end
end, { nargs = '?', complete = 'file', desc = 'Rename the buffer file (and the buffer)' })

-- ============ Telescope pickers that were missing ============
local builtin = require 'telescope.builtin'
-- The ": " register with all its content visible BEFORE pasting.
vim.keymap.set('n', '<leader>s"', builtin.registers, { desc = '[S]earch [R]egisters ("0-"9, a-z, +)' })
-- The command-line history with : in command mode
-- (recover that command from 20 steps ago without pressing up).
vim.keymap.set('n', '<leader>s:', builtin.command_history, { desc = '[S]earch [:] command history' })
-- Same for the search history.
vim.keymap.set('n', '<leader>s;', builtin.search_history, { desc = '[S]earch [/] search history' })
-- Man pages: C/CLI documentation (sqlite3, docker, gcc) without leaving.
vim.keymap.set('n', '<leader>sM', builtin.man_pages, { desc = '[S]earch [M]an pages' })

-- [[ telescope-undo.nvim: the undo tree, navigable ]]
-- undofile (Section 1) already keeps infinite history; this picker
-- makes it VISIBLE: every file state on a timeline with the diff of
-- each change, and <CR> travels to that state. For "what did I touch
-- 20 minutes ago" without g-? archaeology.
vim.pack.add { gh 'debugloop/telescope-undo.nvim' }
pcall(require('telescope').load_extension, 'undo')
vim.keymap.set('n', '<leader>su', function() require('telescope').extensions.undo.undo() end, { desc = '[S]earch [U]ndo history (with diffs)' })
