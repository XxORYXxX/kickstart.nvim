-- ============================================================
-- SECTION 47: UNIVERSAL SNIPPETS (EN) + THE :Snips VIEWER
-- Snippets are English by convention (friendly-snippets, Section 11,
-- for the mainstream; Sections 33/33B/46 for the rare ones). This
-- section adds the two pieces that do not depend on language:
--   * EN universals for ANY filetype: todo/fixme/note/
--     hdr, aware of the buffer's commentstring READ AT
--     EXPANSION time (function_node, not at load): '-- TODO: ' in
--     lua, '// ' in c, '# ' in sh...
--   * :Snips [filetype]: lists in ITS OWN window (the
--     :LangSupport pattern -- data that
--     only lives in an echo does not exist) everything registered
--     for the language.
-- Style note: explicit s/i/f nodes as in 33/33B/46 (no
-- parse_snippet: its escapes would break bash/js bodies).
-- ============================================================

local ls = require 'luasnip'
local s = ls.snippet
local i = ls.insert_node
local f = ls.function_node

-- Prefix/suffix of the CURRENT buffer's comment, read at expansion
-- time (function_node) -- this way 'todo' comments with -- in lua,
-- // in c, # in sh... The '--' fallback covers filetypes with no commentstring.
local function comment_lead()
  local cms = vim.bo.commentstring
  if cms == nil or cms == '' then cms = '-- %s' end
  local lead = (cms:gsub('%%s.*$', '')):gsub('%s+$', '')
  if lead == '' then lead = '--' end
  return lead .. ' '
end

local function comment_tail()
  local cms = vim.bo.commentstring
  if cms == nil or cms == '' then return '' end
  local tail = (cms:match '%%s(.*)$' or ''):gsub('^%s+', '')
  if tail == '' then return '' end
  return ' ' .. tail
end

-- [[ EN UNIVERSALS ]] (filetype 'all' = any buffer)
ls.add_snippets('all', {
  s({ trig = 'todo', dscr = 'TODO comment' }, {
    f(function() return comment_lead() .. 'TODO: ' end),
    i(1, 'what needs doing'),
    f(function() return comment_tail() end),
  }),
  s({ trig = 'fixme', dscr = 'FIXME comment' }, {
    f(function() return comment_lead() .. 'FIXME: ' end),
    i(1, 'what is broken'),
    f(function() return comment_tail() end),
  }),
  s({ trig = 'note', dscr = 'NOTE comment' }, {
    f(function() return comment_lead() .. 'NOTE: ' end),
    i(1, 'something worth remembering'),
    f(function() return comment_tail() end),
  }),
  s({ trig = 'hdr', dscr = 'file header: name, date, author' }, {
    f(function()
      local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':t')
      if name == '' then name = 'filename' end
      return {
        comment_lead() .. name,
        comment_lead() .. 'Date: ' .. os.date '%Y-%m-%d',
        comment_lead() .. 'Author: ',
      }
    end),
    i(0),
  }),
})

-- ------------------------------------------------------------------
-- :Snips [filetype] -- SEEING them (data that
-- only lives in an echo "does not exist" for the user). Lists
-- EVERYTHING registered for the filetype (this config's 33/33B/46/47
-- + friendly-snippets's, if already loaded) in its own window, the
-- :LangSupport pattern: a persistent nofile buffer rewritten in place, q closes,
-- re-run without E937.
-- ------------------------------------------------------------------
local snips_buf

local function snip_dscr(snip)
  local d = snip.dscr
  if d == nil then d = snip.trigger end
  if type(d) == 'table' then d = table.concat(d, ' ') end
  return tostring(d)
end

vim.api.nvim_create_user_command('Snips', function(opts)
  local ft = opts.args ~= '' and opts.args or vim.bo.filetype
  if ft == nil or ft == '' then
    vim.notify('Snips: no filetype in this buffer -- try :Snips python', vim.log.levels.WARN)
    return
  end

  local ok, list = pcall(function() return ls.get_snippets(ft) end)
  local ok_univ, list_univ = pcall(function() return ls.get_snippets 'all' end)
  local rows, rows_univ = {}, {}

  local function collect(target, trig, dscr) target[#target + 1] = string.format('%-14s %s', trig, dscr) end

  if ok then
    for _, snip in ipairs(list or {}) do
      collect(rows, tostring(snip.trigger or '?'), snip_dscr(snip))
    end
  end
  if ok_univ then
    for _, snip in ipairs(list_univ or {}) do
      collect(rows_univ, tostring(snip.trigger or '?'), snip_dscr(snip))
    end
  end
  table.sort(rows)
  table.sort(rows_univ)

  if #rows == 0 and #rows_univ == 0 then
    vim.notify(('Snips: nothing registered for "%s" yet'):format(ft), vim.log.levels.INFO)
    return
  end

  local lines = {
    ('Snippets available for "%s" -- %d total'):format(ft, #rows + #rows_univ),
    '',
    'Sources: friendly-snippets (Section 11) + this config (Sections',
    '33/33B/46 + the universal set below). friendly-snippets lazy-loads',
    'when a file of this filetype is opened, so :Snips <ft> from another',
    'buffer may show less until then.',
    'Expand: type the trigger and pick it in the completion menu (blink.cmp);',
    '        Tab jumps between the highlighted placeholders.',
    '',
    string.format('%-14s %s', 'TRIGGER', 'DESCRIPTION'),
  }
  vim.list_extend(lines, rows)
  if #rows_univ > 0 then
    vim.list_extend(lines, { '', 'Universal (any filetype):' })
    vim.list_extend(lines, rows_univ)
  end
  vim.list_extend(lines, { '', 'q closes this window' })

  if not (snips_buf and vim.api.nvim_buf_is_valid(snips_buf)) then
    snips_buf = vim.api.nvim_create_buf(false, true)
    pcall(vim.api.nvim_buf_set_name, snips_buf, 'Snips')
    vim.bo[snips_buf].buftype = 'nofile'
  end
  for _, win in ipairs(vim.fn.win_findbuf(snips_buf)) do
    pcall(vim.api.nvim_win_close, win, true)
  end
  vim.cmd 'vsplit'
  vim.api.nvim_set_current_buf(snips_buf)
  vim.bo[snips_buf].modifiable = true
  vim.api.nvim_buf_set_lines(snips_buf, 0, -1, false, lines)
  vim.bo[snips_buf].modifiable = false
  -- wrap off: one row per snippet; narrow terminals use zh/zl
  vim.wo.wrap = false
  vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = snips_buf, desc = 'Close the snippet list' })
end, {
  nargs = '?',
  desc = 'Snippets available for the filetype, in a window',
  complete = function() return vim.fn.getcompletion('', 'filetype') end,
})
