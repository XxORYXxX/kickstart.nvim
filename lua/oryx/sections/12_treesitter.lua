-- ============================================================
-- SECTION 12: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================

local gh = require('oryx.util').gh

-- [[ Configure Treesitter ]]
--  Used to highlight, edit, and navigate code
--
--  See `:help nvim-treesitter-intro`

-- NOTE: You can also specify a branch or a specific commit
vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

-- [[ Community parsers: bqn, qsharp, lean (mojo out -- note below) ]]
-- None of them is (yet) in nvim-treesitter's official registry (main).
-- The supported extension point is the `User TSUpdate` autocmd: nvim-
-- treesitter reloads its parser table -- losing mutations -- and
-- re-fires this event on every install()/update()/get_available(), so
-- the entries re-apply themselves always. With `queries = 'queries'`
-- it copies the queries from the parser's own repo (real highlighting,
-- not just parsing). They are registered WITHOUT a pinned revision
-- (default branch) -- accepted in exchange for getting their fixes
-- automatically. Installation verified against install.lua's code (main):
-- without `revision` it uses `repo.branch or 'main'` for the GitHub
-- tarball, and `tree-sitter build` compiles from the src/parser.c they ship.
--   bqn    -> shnarazk/tree-sitter-bqn (the one linked from mlochbaum.github.io/BQN)
--   qsharp -> bezpechno/tree-sitter-qsharp (crates.io: tree-sitter-qsharp)
--   lean   -> Julian/tree-sitter-lean (same author as lean.nvim, Section 6)
-- They need the 'tree-sitter' CLI -- already in the official repos
-- (sudo pacman -S tree-sitter-cli).
--
-- (reviewed) MOJO IS NO LONGER REGISTERED and left the parser list
-- below: HerringtonDarkholme/tree-sitter-mojo does not ship tree-sitter.json
-- and its external scanner is C++ (src/scanner.cc), so `tree-sitter build`
-- compiles ONLY parser.c and the link dies with "undefined reference to
-- `tree_sitter_mojo_external_scanner_*'" -- exactly the error that
-- shows up at startup. The .so is compiled by hand (cc parser.c +
-- c++ scanner.cc) and left in
-- stdpath('data')/site/parser/mojo.so with its queries: the attach
-- autocmd below sees it via get_installed() and highlights like any
-- official parser -- zero changes there.
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  desc = 'Register community parsers (bqn/qsharp/lean)',
  callback = function()
    local parsers = require 'nvim-treesitter.parsers'
    parsers.bqn = {
      install_info = {
        url = 'https://github.com/shnarazk/tree-sitter-bqn',
        queries = 'queries',
      },
      tier = 2,
    }
    parsers.qsharp = {
      install_info = {
        url = 'https://github.com/bezpechno/tree-sitter-qsharp',
        queries = 'queries',
      },
      tier = 2,
    }
    parsers.lean = {
      install_info = {
        url = 'https://github.com/Julian/tree-sitter-lean',
        queries = 'queries',
      },
      tier = 2,
    }
  end,
})

-- Ensure basic parsers are installed
local parsers = {
  'bash',
  'c',
  'diff',
  'html',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'query',
  'vim',
  'vimdoc',
  'regex', -- noice/snacks highlight regex patterns in the cmdline and pickers
  'python',
  'javascript',
  'typescript',
  'cpp',
  'rust',
  'go',
  -- Added to match your actual stack (Java/C# coursework, full-stack web, Docker/Podman, Rust Cargo.toml)
  'java',
  'c_sharp',
  'css',
  'json',
  'yaml',
  'toml',
  'dockerfile',
  'sql',
  'nu', -- Nushell: highlights env.nu / config.nu / any .nu scripts
  'helm', -- recommended by helm-ls.nvim for its extra highlighting features
  'scss', -- your shared robotlight/robottheme styles.scss; `css` alone doesn't cover scss syntax ($vars, nesting, @mixin)
  'asm', -- x86_64 assembly
  -- Added in this pass for the rest of your list (all verified against
  -- lua/nvim-treesitter/parsers.lua on the main branch):
  'tsx', -- .tsx: JSX/TSX -- WITHOUT it, .tsx files had no highlighting (silent bug: typescript only covers .ts)
  'nasm', -- NASM besides 'asm' GAS
  'dart',
  'elixir',
  'heex', -- heex = Phoenix templates
  'ocaml',
  'ocaml_interface',
  'haskell',
  'zig',
  'nim',
  'kotlin',
  'scala', -- scala cubre Chisel (.scala)
  'swift',
  'julia',
  'latex',
  'bibtex',
  'wgsl',
  'systemverilog',
  'hcl',
  'powershell',
  'solidity',
  'racket',
  'bqn',
  'qsharp',
  'lean', -- community ones: registered above via TSUpdate
  -- ('mojo' is NOT here: its .so is compiled by nvim-setup.sh
  -- -- see the long note above the TSUpdate autocmd)
}
-- Only install the ones this nvim-treesitter REALLY knows: get_available()
-- fires TSUpdate (which adds the community ones above) and returns the
-- final list. The old install() with an unknown name is a hard error --
-- this filter makes it resilient to typos and to future renames.
local available_parsers = require('nvim-treesitter').get_available()
local to_install = vim.tbl_filter(function(p) return vim.tbl_contains(available_parsers, p) end, parsers)
require('nvim-treesitter').install(to_install)

---@param buf integer
---@param language string
local function treesitter_try_attach(buf, language)
  -- Check if a parser exists and load it
  if not vim.treesitter.language.add(language) then return end
  -- Enable syntax highlighting and other treesitter features
  vim.treesitter.start(buf, language)

  -- Treesitter folds (commented out before, now active):
  -- foldlevel=99 = everything open by default, so it changes NOTHING
  -- about what you see -- it only makes za/zA fold on demand and zR/zM
  -- do it globally. foldtext='' keeps the first line of the block
  -- visible under '+' (the modern minimal style). Only active where there is a parser.
  -- See `:help folds`
  vim.wo.foldmethod = 'expr'
  vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  vim.wo.foldtext = ''
  vim.wo.foldlevel = 99

  -- Check if treesitter indentation is available for this language, and if so enable it
  -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
  local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

  -- Enable treesitter based indentation
  if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
end

local available_parsers = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local buf, filetype = args.buf, args.match

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end

    local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

    if vim.tbl_contains(installed_parsers, language) then
      -- Enable the parser if it is already installed
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
      require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
    else
      -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
      treesitter_try_attach(buf, language)
    end
  end,
})
