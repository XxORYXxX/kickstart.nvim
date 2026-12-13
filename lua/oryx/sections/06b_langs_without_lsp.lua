-- ============================================================
-- SECTION 6B: LANGUAGES WITHOUT A MATURE LSP (ASP, MiniZinc, BQN, Q#)
-- Honesty first: these four have no established language server today.
-- What CAN be genuinely given to them: highlighting (vim-syntax-clingo
-- for ASP; community treesitter parsers for BQN/Q# in Section 12),
-- commentstrings for gc/gcc, and a runner (:MznRun). No faking an LSP.
-- ============================================================

local gh = require('oryx.util').gh

-- [[ ASP = Answer Set Programming (clingo/potassco) ]]
-- The syntax plugin LINKED from potassco.org/clingo itself
-- ("Syntax highlighting is available for vim and emacs"): rkaminsk/
-- vim-syntax-clingo, from clingo's maintainer. Marks *.lp and *.gringo
-- as filetype 'gringo' with real highlighting + indentation.
-- Loaded eagerly (not lazy) because its only job is ftdetect -- just
-- like nvim-ansible above: it must load before any FileType event
-- so it can make that decision itself.
-- Note: .lp is ALSO used for Prolog sometimes -- if you open a .pl/.pro
-- it is prolog, but an .lp that is Prolog: :setf prolog and done.
vim.pack.add { gh 'rkaminsk/vim-syntax-clingo' }
-- To solve a program: :term clingo % (or :MznRun below for MiniZinc).

-- [[ MiniZinc: :MznRun ]]
-- No LSP and no treesitter parser as of today. :MznRun compiles and
-- solves the current buffer with the default solver and dumps output/
-- errors to the quickfix (minizinc errors come as file:line:col and
-- are navigable by eye inside the listing). Requires 'minizinc' in $PATH (CheckExternalDeps).
vim.api.nvim_create_user_command('MznRun', function()
  local file = vim.fn.expand '%:p'
  if file == '' then
    vim.notify('MznRun: save the buffer first', vim.log.levels.WARN)
    return
  end
  vim.system({ 'minizinc', file }, { text = true }, function(res)
    vim.schedule(function()
      local lines = vim.split((res.stdout or '') .. (res.stderr or ''), '\n')
      lines = vim.tbl_filter(function(l) return l ~= '' end, lines)
      if #lines == 0 then table.insert(lines, '(minizinc returned nothing -- check :messages)') end
      vim.fn.setqflist({}, ' ', { title = 'minizinc ' .. file, lines = lines })
      vim.cmd 'copen'
    end)
  end)
end, { desc = 'MiniZinc: solve the current buffer and see the result in the quickfix' })

-- [[ BQN and Q# ]]
-- BQN: no LSP; highlighting via the community tree-sitter-bqn (Section 12).
-- Run it: :term bqn % (CBQN -- see CheckExternalDeps).
-- Q#: Microsoft does not distribute its language server outside the
-- QDK VS Code extension (microsoft/qsharp-compiler has it, but there is
-- no standalone install); highlighting via the community tree-sitter-qsharp
-- (Section 12). Compile: dotnet with the QDK. If an LSP ever ships
-- standalone, the gap is one more entry in `servers` (Section 6).

-- [[ Commentstrings for the filetypes Neovim does not know ]]
-- Without this, gc/gcc/ado do not work in the new languages. Only set
-- if the filetype has no commentstring of its own (nothing builtin is overridden).
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('commentstrings-exotic', { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].commentstring ~= '' then return end
    local cs = {
      mojo = '# %s', -- Mojo comments like Python
      qsharp = '// %s',
      bqn = '# %s',
      minizinc = '%% %s', -- MiniZinc and ASP comment with %
      gringo = '%% %s',
      wgsl = '// %s',
      solidity = '// %s',
    }
    if cs[ev.match] then vim.bo[ev.buf].commentstring = cs[ev.match] end
  end,
})
