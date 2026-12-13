-- ============================================================
-- SECTION 28: LATEX -- build and forward search
-- nvim-lspconfig's texlab config already defines :LspTexlabBuild and
-- :LspTexlabForward (textDocument/build and textDocument/forwardSearch,
-- using the build/forwardSearch settings from Section 6). This section
-- only adds the short :TexlabBuild / :TexlabForward aliases and the
-- <leader>lb / <leader>lf keymaps. LspAttach is used instead of FileType
-- because texlab attaches after the FileType event fires.
-- ============================================================

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('texlab-extras', { clear = true }),
  desc = 'LaTeX: build and forward-search commands/keymaps',
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client or client.name ~= 'texlab' then return end
    local buf = event.buf

    local function forward_search()
      if vim.fn.executable 'zathura' ~= 1 then
        vim.notify('TexlabForward: requires zathura (pacman -S zathura zathura-pdf-mupdf)', vim.log.levels.WARN)
        return
      end
      vim.cmd.LspTexlabForward()
    end

    vim.api.nvim_buf_create_user_command(buf, 'TexlabBuild', function() vim.cmd.LspTexlabBuild() end, { desc = 'LaTeX: build (tectonic via texlab)' })
    vim.api.nvim_buf_create_user_command(buf, 'TexlabForward', forward_search, { desc = 'LaTeX: synctex from cursor to the PDF (zathura)' })
    vim.keymap.set('n', '<leader>lb', vim.cmd.LspTexlabBuild, { buffer = buf, desc = 'LaTeX: [B]uild (tectonic via texlab)' })
    vim.keymap.set('n', '<leader>lf', forward_search, { buffer = buf, desc = 'LaTeX: [F]orward search to the PDF' })
  end,
})
