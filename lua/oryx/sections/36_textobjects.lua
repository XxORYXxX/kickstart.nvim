-- ============================================================
-- SECTION 36: TREESITTER TEXTOBJECTS -- syntax objects and jumps
-- The companion the Section 12 parsers were missing: the 40+ parsers
-- installed already highlight and fold; with textobjects they ALSO answer
-- "select this function" (vam / vim) or "jump to the next class"
-- (]]). And unlike Neovim's builtin ]m (which only works in 4-5
-- filetypes via ftplugin), the treesitter version understands THE 39
-- languages you have parsed -- same muscle,
-- universal coverage.
--
--   am / im   around/inner method or function   (V: whole line)
--   ac / ic   around/inner [c]lass / struct / module
--   aC        around [C]omment (whole block)
--   ]m / [m   start of the next/previous function   (overrides builtin
--             ]m: that one only worked for lua/python)
--   ]M / [M   END of the next/previous function
--   ]] / [[   start of the next/previous class
--   ][ / []   end of the next/previous class
--   ]a / [a   next/previous [a]rgument/parameter
--
-- NOTE on coexistence with mini.ai (Section 4): mini.ai's 'a'/'i'
-- prefixes and these two-letter objects coexist through the same
-- mechanism as always -- Vim waits timeoutlen (300ms) after 'a' to see
-- whether an 'm' follows (this) or it stands alone (mini.ai waits for
-- its object). Normal typing: the longest sequence always wins. Pressing
-- 'a' and waiting 300ms: mini.ai stays waiting for ITS character -- and
-- 'm' would give it an unknown-object error (which does NOT come from
-- this section's mappings).
--
-- The swap module (swap arguments) exists but is deliberately not
-- mapped: there are already three families of ]x/[x and one more would
-- be noise. If you want it: require('nvim-treesitter-textobjects.swap').swap_next
-- '@parameter.inner' to the key you choose.
--
-- The repeatable_move module (; and , to repeat the last jump) is
-- ALSO unmapped: flash.nvim (Section 22) already owns ; and , in its
-- char mode (f/F/t/T with labels) -- wiring them here would break that.
-- flash wins, since it is the one configured first.
-- ============================================================

local gh = require('oryx.util').gh

-- branch main = the version for the nvim-treesitter main that Section
-- 12 already uses (the old master branch was for the old treesitter module).
vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter-textobjects', version = 'main' } }

require('nvim-treesitter-textobjects').setup {
  select = {
    -- Jump forward if the object is not under the cursor (like
    -- targets.vim): vim from anywhere inside a function's body
    -- selects that function, not only from inside its delimiters.
    lookahead = true,
    -- am/im select the whole function in line mode (V), the
    -- arguments in char mode (v) -- what one expects from each.
    selection_modes = {
      ['@parameter.outer'] = 'v', -- charwise
      ['@function.outer'] = 'V', -- linewise
      ['@class.outer'] = 'V', -- linewise
    },
  },
  move = {
    -- The ]m/]] jumps leave a trace in the jumplist: <C-o> takes you back.
    set_jumps = true,
  },
}

local select = require 'nvim-treesitter-textobjects.select'
local move = require 'nvim-treesitter-textobjects.move'

---Helper: text object in visual and operator mode (vam, cim, diam...).
---@param keys string
---@param capture string textobjects.scm query
---@param desc string
local function sel(keys, capture, desc)
  vim.keymap.set({ 'x', 'o' }, keys, function() select.select_textobject(capture, 'textobjects') end, { desc = desc })
end

---Helper: jump between objects (normal, visual and operator).
---@param keys string
---@param fn string name of the move function
---@param capture string
---@param desc string
local function mv(keys, fn, capture, desc)
  vim.keymap.set({ 'n', 'x', 'o' }, keys, function() move[fn](capture, 'textobjects') end, { desc = desc })
end

-- Functions: 90% of the use. vam = "visual around method".
sel('am', '@function.outer', '[A]round [M]ethod/function')
sel('im', '@function.inner', '[I]nside [M]ethod (without the signature)')
-- Classes/structs/modules: ac = "around class".
sel('ac', '@class.outer', '[A]round [C]lass/struct')
sel('ic', '@class.inner', '[I]nside [C]lass')
-- Comments: vaC selects the whole comment block. iC is not mapped
-- because @comment.inner is the "text only" part and is almost never
-- what one wants with comments.
sel('aC', '@comment.outer', '[A]round [C]omment (block)')

-- Jumps between functions (]M = end: useful for "put me at the end of
-- this function to add a return").
mv(']m', 'goto_next_start', '@function.outer', 'Next function (start)')
mv('[m', 'goto_previous_start', '@function.outer', 'Previous function (start)')
mv(']M', 'goto_next_end', '@function.outer', 'Next function (end)')
mv('[M', 'goto_previous_end', '@function.outer', 'Previous function (end)')

-- Jumps between classes. ]] / [[ were classic Vim's "next section"
-- (which guessed with brackets and braces); the treesitter version knows
-- what a real class is, in all 39 languages.
mv(']]', 'goto_next_start', '@class.outer', 'Next class (start)')
mv('[[', 'goto_previous_start', '@class.outer', 'Previous class (start)')
mv('][', 'goto_next_end', '@class.outer', 'Next class (end)')
mv('[]', 'goto_previous_end', '@class.outer', 'Previous class (end)')

-- Arguments: navigate the parameter list of a signature or the
-- arguments of a call without counting commas by hand.
mv(']a', 'goto_next_start', '@parameter.outer', 'Next argument')
mv('[a', 'goto_previous_start', '@parameter.outer', 'Previous argument')

-- Bonus without a keymap: @call.outer (the whole call with arguments)
-- is available to query by hand when mini.ai does not catch it:
--   :lua require('nvim-treesitter-textobjects.select').select_textobject('@call.outer', 'textobjects', 'V')
