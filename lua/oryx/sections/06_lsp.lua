-- ============================================================
-- SECTION 6: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================

local gh = require('oryx.util').gh

-- [[ LSP URI tolerance shim ]]
-- Some language servers deliver plain filesystem paths in fields where
-- the LSP spec requires a URI. SonarLint's server is the known case: its
-- sonarlint/listFilesInFolder request (project autobinding -- sent when
-- a Java/Gradle/Maven project is opened and no SonarQube/SonarCloud
-- project is bound yet) carries the workspace folder as a bare path, and
-- sonarlint.nvim feeds that value straight into vim.uri_to_fname().
-- Neovim's vim.uri.uri_to_fname hard-fails on scheme-less values ("URI
-- must contain a scheme"), which kills the request handler; the server
-- then reports the client error back as a red "Parse failed. Error
-- message: ... URI must contain a scheme: <project root>" notification.
-- Upgrading scheme-less absolute paths to file URIs before core sees
-- them makes the autobinding request complete (SonarLint then actually
-- starts analyzing the project). Real URIs (file://, jdt://, ...) pass
-- through untouched, and bufadd() still maps the decoded path onto the
-- buffer already open for that file. This runs before any client starts,
-- so it covers every server, not only SonarLint.
local function ensure_file_scheme(uri)
  if type(uri) == 'string' and not uri:match '^%w+://' then
    if uri:sub(1, 1) == '/' then
      return 'file://' .. uri
    elseif uri:match '^%a:[/\\]' then
      return (('file:///' .. uri):gsub('\\', '/'))
    end
  end
  return uri
end

-- Neovim exposes these helpers differently across releases: older builds
-- put them behind the vim.uri field, 0.12 ships them as flat globals
-- backed by the same module table. Work through the module itself, then
-- re-expose every entry point so both access styles stay covered.
local ok_uri, uri_module = pcall(function() return package.loaded['vim.uri'] or require 'vim.uri' end)
if ok_uri and type(uri_module) == 'table' and uri_module.uri_to_fname then
  local orig_uri_to_fname = uri_module.uri_to_fname
  ---@param uri string
  ---@return string
  uri_module.uri_to_fname = function(uri) return orig_uri_to_fname(ensure_file_scheme(uri)) end

  local orig_uri_to_bufnr = uri_module.uri_to_bufnr
  ---@param uri string
  ---@return integer
  uri_module.uri_to_bufnr = function(uri) return orig_uri_to_bufnr(ensure_file_scheme(uri)) end
end

-- sonarlint.nvim predates the module API and calls the flat globals
-- (vim.uri_to_fname and friends); re-exposing them here keeps the plugin
-- working whether the running Neovim ships them or not.
local uri_api = ok_uri and type(uri_module) == 'table' and uri_module or {}
vim.uri_to_fname = uri_api.uri_to_fname or vim.uri_to_fname
vim.uri_to_bufnr = uri_api.uri_to_bufnr or vim.uri_to_bufnr
vim.uri_from_fname = uri_api.uri_from_fname or vim.uri_from_fname
vim.uri_from_bufnr = uri_api.uri_from_bufnr or vim.uri_from_bufnr

-- Neovim has no built-in .nu -> 'nu' filetype detection (unlike .py, .rs,
-- etc). Without this, env.nu/config.nu never get filetype 'nu', which
-- means the `nushell` LSP entry below (and the 'nu' treesitter parser)
-- never trigger no matter how they're configured -- this is almost
-- certainly why the LSP wasn't starting.
vim.filetype.add { extension = { nu = 'nu' } }
-- OpenTofu's own `.tofu` extension (for files meant to be OpenTofu-only,
-- distinct from the shared `.tf`) isn't built into Neovim yet -- same
-- category of gap as `.nu` above. Mapped to the `terraform` filetype so
-- tofu_ls (below) attaches to it the same as regular .tf files.
vim.filetype.add { extension = { tofu = 'terraform' } }

-- Same kind of gap as .nu/.tofu above, for the new languages:
-- extensions Neovim does not detect out of the box (or detects differently).
-- .mojo  -> Mojo (Modular)            .bqn -> BQN
-- .mzn   -> MiniZinc                  .wgsl-> WGSL (WebGPU shaders)
-- .hcl   -> generic HCL (Nomad etc; .tf is already detected as terraform)
-- .sol   -> Solidity                  .qs  -> Q# (QDK)
-- .zon   -> zig build files (build.zig.zon) -- sintaxis Zig
vim.filetype.add {
  extension = {
    mojo = 'mojo',
    bqn = 'bqn',
    mzn = 'minizinc',
    wgsl = 'wgsl',
    hcl = 'hcl',
    sol = 'solidity',
    qs = 'qsharp',
    zon = 'zig',
  },
}

-- [[ LSP Configuration ]]
-- Brief aside: **What is LSP?**
--
-- LSP is an initialism you've probably heard, but might not understand what it is.
--
-- LSP stands for Language Server Protocol. It's a protocol that helps editors
-- and language tooling communicate in a standardized fashion.
--
-- In general, you have a "server" which is some tool built to understand a particular
-- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
-- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
-- processes that communicate with some "client" - in this case, Neovim!
--
-- LSP provides Neovim with features like:
--  - Go to definition
--  - Find references
--  - Autocompletion
--  - Symbol Search
--  - and more!
--
-- Thus, Language Servers are external tools that must be installed separately from
-- Neovim. This is where `mason` and related plugins come into play.
--
-- If you're wondering about lsp vs treesitter, you can check out the wonderfully
-- and elegantly composed help section, `:help lsp-vs-treesitter`

-- Useful status updates for LSP.
vim.pack.add { gh 'j-hui/fidget.nvim' }
require('fidget').setup {}

--  This function gets run when an LSP attaches to a particular buffer.
--    That is to say, every time a new file is opened that is associated with
--    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
--    function will be executed to configure the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    -- NOTE: Remember that Lua is a real programming language, and as such it is possible
    -- to define small helper and utility functions so you don't have to repeat yourself.
    --
    -- In this case, we create a function that lets us more easily define mappings specific
    -- for LSP related items. It sets the mode, buffer and description for us each time.
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    -- Rename the variable under your cursor.
    --  Most Language Servers support renaming across files, etc.
    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

    -- Execute a code action, usually your cursor needs to be on top of an error
    -- or a suggestion from your LSP for this to activate.
    map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

    -- WARN: This is not Goto Definition, this is Goto Declaration.
    --  For example, in C this would take you to the header.
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- The following two autocommands are used to highlight references of the
    -- word under your cursor when your cursor rests there for a little while.
    --    See `:help CursorHold` for information about when this is executed
    --
    -- When you move your cursor, the highlights will be cleared (the second autocommand).
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
        end,
      })
    end

    -- The following code creates a keymap to toggle inlay hints in your
    -- code, if the language server you are using supports them
    --
    -- This may be unwanted, since they displace some of your code
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
    end
  end,
})

-- Needed before `servers` below, since jsonls/yamlls call require('schemastore') at table-construction time.
vim.pack.add { gh 'b0o/SchemaStore.nvim' }

-- nvim-ansible: sets the filetype to `yaml.ansible` for playbooks/roles
-- (detected via path patterns like tasks/roles/handlers, or `hosts:`/
-- `tasks:` content) so ansiblels (below) actually attaches -- without
-- this, ansiblels silently never attaches to a plain `.yml` (confirmed:
-- this is a real, commonly-hit gotcha in ansible-language-server's own
-- issue tracker, not a hypothetical). This CAN'T be lazy-loaded like
-- everything else in this file: its whole job is deciding the filetype
-- in the first place, which has to happen before any FileType event
-- could possibly fire to trigger a lazy load. Same author as nvim-jdtls/
-- nvim-dap-python/nvim-dap-go, already trusted elsewhere in this file.
vim.pack.add { gh 'mfussenegger/nvim-ansible' }

-- helm-ls.nvim: same category as nvim-ansible above -- sets the filetype
-- to `helm` for chart template files (and a distinct `yaml.helm-values`
-- for values.yaml specifically) so the RIGHT LSP attaches to each. This
-- is the actual fix for the Helm/yamlls false-positive problem flagged
-- earlier: yamlls stops attaching to templates/*.yaml once their
-- filetype isn't `yaml` anymore, and helm_ls (in the servers table
-- below) takes over there instead -- it understands the Go-template
-- syntax AND internally forwards the parts it can to yaml-language-
-- server for real schema validation (confirmed straight from helm-ls's
-- own README, not just highlighting). values.yaml keeps BOTH yamlls and
-- helm_ls attached on purpose (pure YAML there, benefits from both).
-- Recommended over the older towolf/vim-helm per helm-ls's own docs,
-- which specifically flags vim-helm as causing problems outside lazy.nvim.
vim.pack.add { gh 'qvalentin/helm-ls.nvim' }
require('helm-ls').setup {}
-- Recommended by helm-ls.nvim's own README for correctly handling
-- wrapped lines -- scoped to just `helm` buffers, not global, so it
-- doesn't change how conceal works anywhere else (markdown, etc).
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'helm',
  desc = 'helm-ls.nvim recommended conceallevel',
  callback = function() vim.wo.conceallevel = 2 end,
})

-- Enable the following language servers
--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
--  See `:help lsp-config` for information about keys and how to configure
-- texlab settings computed on the fly: build with tectonic
-- -- the same binary you already use for snacks.image, zero new
-- dependencies -- instead of the default latexmk (which would ask for
-- a full texlive). Forward search with zathura ONLY if it exists; if not,
-- the setting is not even sent and :TexlabForward (Section 28) warns when used.
local texlab_settings = (function()
  local s = {
    texlab = {
      build = {
        executable = 'tectonic',
        args = { '%f' },
        onSave = false, -- build on demand (<leader>lb), not on every save
      },
    },
  }
  if vim.fn.executable 'zathura' == 1 then s.texlab.forwardSearch = {
    executable = 'zathura',
    args = { '--synctex-forward', '%l:1:%f', '%p' },
  } end
  return s
end)()

---@type table<string, vim.lsp.Config>
local servers = {
  -- --clang-tidy is the C/C++ equivalent of rust_analyzer's clippy setting
  -- above: without it clangd only flags compile errors, not lint-level
  -- issues (unused vars, modernize-*, bugprone-*, etc).
  clangd = { cmd = { 'clangd', '--clang-tidy', '--background-index' } },
  -- CONFIRMED legitimate, not dead weight: your real package list shows
  -- both `gopls` AND `delve` installed directly (not just `go` itself),
  -- which only makes sense if you're actually writing/debugging Go.
  gopls = {},
  pyright = {},
  -- phpactor over intelephense: fully open source and Mason-installable
  -- with no extra steps. intelephense is more feature-complete but its
  -- free tier is missing some premium features (paid license unlocks the
  -- rest) -- given php-cs-fixer and phpstan-bin (both fully free) are
  -- already in your package list, phpactor keeps the whole PHP stack
  -- license-free. Swap the key to `intelephense = {}` if you'd rather
  -- have the more complete (partially paid) one.
  phpactor = {},
  -- ruby_lsp (Shopify's, actively maintained) -- your package list has
  -- `ruby` and `rubocop` but no LSP at all yet.
  ruby_lsp = {},
  -- The rest of your package list, added on request. Lower confidence
  -- than gopls/phpactor/ruby_lsp above (no confirmed formatter/debugger
  -- alongside these, just the compiler/runtime) -- but all standard
  -- nvim-lspconfig entries, so no custom cmd needed for any of them.
  clojure_lsp = {}, -- pairs with `leiningen` in your package list
  elixirls = {}, -- the mature, AUR-packaged choice (`elixir-ls`). Elixir's
  -- own team is merging ElixirLS+NextLS+Lexical into a new official
  -- server called "Expert" (hit RC in March 2026), but it's too new for
  -- me to confirm solid Arch packaging or nvim-lspconfig support yet --
  -- worth revisiting in a few months.
  zls = {}, -- Zig -- note zls versions track zig versions closely; if it
  -- won't attach, check `zls --version` vs `zig version` compatibility first.
  nim_langserver = {}, -- confirmed correct key name straight from nvim-lspconfig
  vala_ls = {},
  ocamllsp = {}, -- OCaml -- installed via `opam install ocaml-lsp-server`,
  -- not pacman/AUR (you already have opam). Binary name is `ocamllsp`.
  denols = {}, -- nvim-lspconfig already auto-excludes ts_ls/eslint from
  -- deno projects and vice versa (confirmed in its own changelog), so
  -- this coexists with your existing TS/JS setup without extra config.
  hls = {}, -- Haskell. Your package list shows a huge haskell-* dependency
  -- chain, but that's the common signature of some OTHER app being
  -- written in Haskell and pulling in its libs, not necessarily you
  -- writing Haskell -- lower confidence than the rest here, included
  -- since you asked.
  -- OpenTofu, not terraformls: tofu_ls is OpenTofu's own dedicated LSP
  -- (maintained by the OpenTofu Core Team, a distinct project from
  -- HashiCorp's terraform-ls). Both would attach to the SAME .tf files
  -- if enabled together -- the exact double-LSP problem already found
  -- and fixed twice in this file (noice/fidget, noice/blink.cmp) -- so
  -- this is one or the other, not both. Picked tofu_ls since you're
  -- moving to OpenTofu; it's a compatible drop-in for existing .tf too.
  tofu_ls = {},
  -- Needs filetype `yaml.ansible` specifically, not plain `yaml` --
  -- nvim-ansible (added below, outside this table since it's an
  -- ftdetect plugin) sets that automatically. yamlls (already in this
  -- table for plain `yaml`) still attaches too on `yaml.ansible` buffers
  -- -- Neovim treats dotted filetypes as compound, so both fire; this is
  -- intentional/standard for Ansible, not a duplicate.
  ansiblels = {},
  -- Bridges to yaml-language-server internally for real schema
  -- validation on the parts of a chart template it can safely convert to
  -- plain YAML -- see the note above nvim-ansible/helm-ls.nvim for the
  -- full reasoning. `yaml-language-server` is the same binary Mason
  -- already installs for your `yamlls` entry, just referenced by name here.
  -- Confirmed Mason-manageable (helm-ls's own README: `:MasonInstall
  -- helm-ls`) -- auto-installs via `ensure_installed` below like
  -- everything else here, no manual paru install needed for this one.
  helm_ls = {
    settings = {
      ['helm-ls'] = {
        yamlls = { path = 'yaml-language-server' },
      },
    },
  },
  -- dartls is NOT here: flutter-tools.nvim (added below) configures it
  -- directly and explicitly warns against also setting it up via
  -- lspconfig -- doing both launches two dartls instances at once
  -- (confirmed as a real, reported bug in that plugin's own issue
  -- tracker, not just a theoretical concern).
  -- All of the above format via LSP fallback (already the default) --
  -- didn't wire up separate CLI formatters since I couldn't verify every
  -- exact conform.nvim key name with the same confidence as the rest of
  -- this file (learned that lesson from clang-format vs clang_format
  -- earlier). ocamllsp/zls/clojure-lsp/dartls/nim_langserver all
  -- implement textDocument/formatting natively, so this isn't a gap.
  rust_analyzer = {
    -- Prefer Mason's rust-analyzer (bypasses rustup's rust-analyzer shim,
    -- which is often slow to spawn or breaks if the active toolchain
    -- doesn't have the component installed -- a real problem when you're
    -- juggling host + cross targets). Falls back to whatever's on $PATH
    -- if Mason hasn't finished installing it yet (fresh machine), instead
    -- of hard-failing with ENOENT like the old hardcoded path did.
    cmd = (function()
      local mason_bin = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'bin', 'rust-analyzer')
      if vim.uv.fs_stat(mason_bin) then return { mason_bin } end
      return { 'rust-analyzer' }
    end)(),
    -- NOTE on cross-compilation (aarch64/armv7/mipsel targets): this cmd
    -- fix is unrelated to rust-analyzer analyzing the WRONG target. That's
    -- controlled per-project, not here -- drop a `.cargo/config.toml` with
    -- `[build]\ntarget = "aarch64-unknown-linux-gnu"` (or whatever target)
    -- in the robot project's root, and both `cargo build` and
    -- rust-analyzer will pick it up automatically. Don't hardcode a target
    -- globally here or your non-embedded Rust projects break.
    settings = {
      ['rust-analyzer'] = {
        -- Default is `cargo check` on save, which only catches compile
        -- errors. This switches it to `cargo clippy`, which is a superset
        -- (still catches everything check does, plus lint warnings) --
        -- pure upside, same underlying command either way.
        check = { command = 'clippy' },
      },
    },
  },
  --
  -- Some languages (like typescript) have entire language plugins that can be useful:
  --    https://github.com/pmizio/typescript-tools.nvim
  --
  -- But for many setups, the LSP (`ts_ls`) will work just fine
  ts_ls = {},

  -- Added to actually cover your stack (HTML5/CSS/Tailwind/YAML/Node+Express/Java/C#/SQL/Angular) --
  -- the servers above were only C/C++/Go/Python/TS/Lua.
  html = {},
  cssls = {}, -- also handles .scss natively (same vscode-css-languageservice backend), so no separate scss server needed
  -- Assembly (x86/x86_64/ARM/RISC-V). Hover docs per instruction,
  -- completion, go-to-definition -- genuinely useful when learning asm
  -- from scratch, since you can query what each instruction does
  -- without leaving the file. Installed via `cargo install asm-lsp`
  -- (it's a Rust crate, not a pacman/AUR package -- you already have
  -- cargo). Optional per-project `.asm-lsp.toml` picks the assembler
  -- flavor (gas/nasm) and instruction set if the defaults guess wrong.
  asm_lsp = {},
  -- SchemaStore.nvim (added below, outside `servers`, then referenced
  -- here) gives these two real schema-backed validation for package.json,
  -- tsconfig.json, GitHub Actions workflows, docker-compose.yml, etc,
  -- instead of just generic JSON/YAML syntax checking.
  jsonls = {
    settings = { json = { schemas = require('schemastore').json.schemas(), validate = { enable = true } } },
  },
  yamlls = {
    settings = {
      yaml = {
        -- Must disable yamlls' own built-in schemaStore to use this
        -- plugin's (more complete, community-maintained) catalog instead.
        schemaStore = { enable = false, url = '' },
        schemas = require('schemastore').yaml.schemas(),
      },
    },
  },
  tailwindcss = {}, -- attaches on html/css/js/ts/jsx/tsx/vue/svelte; root-detects via tailwind.config.* or falls back to .git, so Tailwind v4's CSS-only config (NeoPlastic) still attaches fine
  bashls = {},
  -- Dockerfile/compose LSP -- you had the `dockerfile` treesitter parser
  -- (highlighting) but nothing providing diagnostics/completion for
  -- either file, relevant given the Podman/Docker work.
  dockerls = {},
  docker_compose_language_service = {},
  eslint = {}, -- pairs with your Node/Express projects; separate from ts_ls
  nushell = {}, -- built into nvim-lspconfig; runs `nu --lsp` using the `nu` binary you already have as your shell

  -- Java is handled by nvim-jdtls below instead of a bare LSP entry -- see
  -- the "[[ Java: nvim-jdtls ]]" block after this LSP loop. Per upstream
  -- docs, jdtls must NOT also be enabled via vim.lsp.enable('jdtls') when
  -- using nvim-jdtls's start_or_attach, so it's intentionally not a key here.

  -- MySQL. Requires a `.sqllsrc.json` at the project root or this won't
  -- attach at all (root_dir literally returns nil without it) -- you said
  -- you'll write that file yourself, so no default provided here.
  sqlls = {},

  -- Angular. nvim-lspconfig's bundled config already resolves
  -- @angular/language-service from the project's own node_modules (bun's
  -- default install layout is a normal node_modules dir, same as npm/pnpm,
  -- so this needs no special-casing) and falls back to Mason's own copy
  -- if the project doesn't have it. Needs angular.json or nx.json at the
  -- project root to attach. lspconfig only sets root_markers, so without
  -- workspace_required it also attached to every loose .ts/.html file.
  angularls = { workspace_required = true },

  -- C# is now handled by roslyn.nvim below instead of omnisharp -- see
  -- the "[[ C# via Roslyn ]]" block after this LSP loop.

  -- ============ NEW LANGUAGES (the ones missing from your list) ============
  -- All names verified against nvim-lspconfig master (doc/configs.md)
  -- and the packages against Mason's registry (package.yaml -> neovim.lspconfig).

  -- PowerShell. Mason: 'powershell-editor-services'. The server needs the
  -- 'pwsh' runtime in $PATH (PSES is a PowerShell app): pacman -S powershell.
  -- Formatea via LSP (PSScriptAnalyzer integrado). Treesitter: parser 'powershell'.
  powershell_es = {},

  -- Solidity: the Nomic Foundation variant (the Hardhat team), actively
  -- maintained -- better than 'solidity_ls' (vscode-solidity, abandoned) or
  -- 'solidity' (needs an exact solc version). Mason:
  -- 'nomicfoundation-solidity-language-server'. Formateo: forge_fmt (conform).
  solidity_ls_nomicfoundation = {},

  -- Kotlin. Mason: 'kotlin-language-server'. Formateo: ktlint (conform).
  -- NOTE: this is fwcd's server; on huge Gradle projects it is slow on
  -- the first indexing -- normal, do not kill it while it indexes.
  kotlin_language_server = {},

  -- Scala (and therefore Chisel: Chisel's .scala files are plain Scala and
  -- Metals understands them via their build.sbt; the generated FIRRTL is
  -- not worth opening). NOT in Mason: `paru -S metals` (AUR --
  -- reviewed: coursier/cs is no longer needed at all). The nvim-metals
  -- plugin exists for extras (DAP against test suites, icons); the plain
  -- lspconfig metals already gives nav/completion/diagnostics, which is
  -- what matters. Formatting: scalafmt (conform; also in AUR).
  metals = {},

  -- Julia. Mason: 'julia-lsp' (LanguageServer.jl in Mason's own env).
  -- Honest warning: julials takes 30-60s on the FIRST start (Julia's JIT);
  -- subsequent ones are faster. Formatting: runic (Runic.jl, conform).
  julials = {},

  -- Swift. NOT in Mason: sourcekit-lsp ships with the Swift toolchain
  -- (AUR: `paru -S swift-bin` -- Swift is NOT in the official repos).
  -- Formats via LSP. Swift only: lspconfig's default also claims
  -- c/cpp/objc/objcpp, which clangd already owns (duplicate diagnostics).
  sourcekit = { filetypes = { 'swift' } },

  -- TOML (Cargo.toml, pyproject.toml, configs). Mason: 'taplo'.
  -- Schema-aware completion/validation; formatting via LSP.
  taplo = {},

  -- SystemVerilog. Mason: 'svlangserver' (npm, from imc-trading). Verible
  -- (verible-ls, Google) is the alternative -- svlangserver has better
  -- sequences/assertions support. Formatting: 'verible' (conform, runs
  -- verible-verilog-format). Parser: 'systemverilog' (gmlarumbe).
  svlangserver = {},

  -- WGSL (WebGPU shaders; Bevy's too). Mason: 'wgsl-analyzer'.
  -- Also installable via cargo. Treesitter parser: 'wgsl'.
  wgsl_analyzer = {},

  -- LaTeX. Mason: 'texlab'. The :TexlabBuild / :TexlabForward commands
  -- (compile with tectonic and synctex->zathura jump) are really
  -- implemented in Section 28, with <leader>lb / <leader>lf in tex
  -- buffers. Formatting: latexindent (conform, ships with texlive).
  -- Snacks.image already renders inline LaTeX math (Section 4). If someday
  -- you want IDE-style build+viewer integration: vimtex is the step.
  texlab = { settings = texlab_settings },

  -- Grammar/style for prose (LanguageTool, offline), in English
  -- ('language' accepts BCP47 'en-US', 'en-GB'...). lspconfig's default
  -- filetypes also include html/xhtml, where it flags markup and code as
  -- spelling errors, so the list is restricted to prose formats.
  -- If it over-highlights: settings.ltex.disabledRules or drop the entry.
  ltex = {
    filetypes = { 'tex', 'plaintex', 'bib', 'markdown', 'rst', 'org', 'quarto', 'rmd', 'gitcommit', 'text', 'mail' },
    settings = { ltex = { language = 'en-US' } },
  },

  -- Mojo. NOT in Mason: since Mojo 1.0 the official language distribution
  -- is the `mojo` PyPI package, installed with `uv tool install mojo`:
  -- it leaves in ~/.local/bin (a dir Section 1 prepends to $PATH) the
  -- `mojo` compiler, `mojo-lsp-server`, `mojo-lldb` / `lldb-dap`
  -- (debugger) and `mojo format` (verified against 1.1.0; the old
  -- `curl get.modular.com | sh` + `modular install mojo` route only
  -- officially supported Ubuntu/Fedora and its CLI is deprecated).
  -- Formatting: mojo_format (conform). Parser: .so compiled by hand by
  -- nvim-setup.sh (:TSInstall mojo cannot work, see Section 12).
  -- NOTE: Mojo 1.x REMOVED `fn` -- everything is `def` now (a textual
  -- compilador: "'fn' has been removed; use 'def' instead").
  mojo = {},

  -- Racket. NOT in Mason: `raco pkg install racket-langserver` (you need
  -- racket: pacman -S racket). Treesitter parser 'racket' (official).
  racket_langserver = {},

  -- Prolog (SWI-Prolog). NOT in Mason: the LSP is a swipl PACK:
  --   swipl -g "pack_install(lsp_server)."
  -- (see :CheckExternalDeps). Attaches to prolog buffers if 'swipl' exists.
  prolog_ls = {},

  -- Ruff as an LSP: LIVE diagnostics while you type (pyright only gives
  -- the type ones). pyright=types/hover, ruff=lint+imports -- the modern
  -- standard pair (the one LazyVim ships). Its hover is turned off so K
  -- keeps giving pyright's (ruff would return rule docs, not the type).
  -- Mason: 'ruff' (you also have it system-wide; whichever is found is used).
  ruff = {
    capabilities = { textDocument = { hoverProvider = false } },
  },

  -- Special Lua Config, as recommended by neovim help docs
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
      end

      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
        runtime = {
          version = 'LuaJIT',
          path = { 'lua/?.lua', 'lua/?/init.lua' },
        },
        workspace = {
          checkThirdParty = false,
          -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
          --  See https://github.com/neovim/nvim-lspconfig/issues/3189
          library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
            '${3rd}/luv/library',
            '${3rd}/busted/library',
          }),
        },
      })
    end,
    ---@type lspconfig.settings.lua_ls
    settings = {
      Lua = {
        format = { enable = false }, -- Disable formatting (formatting is done by stylua)
      },
    },
  },
}

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

-- Automatically install LSPs and related tools to stdpath for Neovim
-- Custom registry added for Roslyn (C#): it isn't in Mason's core registry yet.
require('mason').setup {
  registries = {
    'github:mason-org/mason-registry',
    'github:Crashdummyy/mason-registry',
  },
}

-- Ensure the servers and tools above are installed
--
-- To check the current status of installed tools and/or manually install
-- other tools, you can run
--    :Mason
--
-- You can press `g?` for help in this menu.

-- Servers whose binary Mason does NOT install (the value is the binary
-- to look for in $PATH). It serves two purposes: (a) excluding them
-- from ensure_installed so mason-tool-installer does not warn while
-- searching for packages that do not exist, and (b) the loop below
-- only enables these if the binary is present -- so a machine without
-- the tool degrades silently instead of spitting ENOENT errors on that filetype.
--   nushell            -> the LSP travels inside the `nu` binary
--   mojo               -> mojo-lsp-server (uv tool, into ~/.local/bin)
--   sourcekit          -> sourcekit-lsp (Swift toolchain, AUR swift-bin)
--   metals             -> `paru -S metals` (AUR; cs/coursier no longer needed)
--   racket_langserver  -> `raco pkg install racket-langserver`
--   prolog_ls          -> `swipl -g "pack_install(lsp_server)."`
local unmanaged = {
  nushell = 'nu',
  mojo = 'mojo-lsp-server',
  sourcekit = 'sourcekit-lsp',
  metals = 'metals',
  racket_langserver = 'racket',
  prolog_ls = 'swipl',
}
local mason_bin_dir = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'bin')
local ensure_installed = {}
for name in pairs(servers) do
  if not unmanaged[name] then table.insert(ensure_installed, name) end
end
vim.list_extend(ensure_installed, {
  -- Only list tools here that AREN'T already a key in `servers` above.
  -- 'pyright' and 'rust-analyzer' were duplicated here before -- harmless
  -- (mason-tool-installer just skips already-covered entries) but dead weight.
  'stylua', -- Lua formatter, not an LSP, so it has no entry in `servers`
  'roslyn', -- C# LSP, from the Crashdummyy registry above; see roslyn.nvim block below
  'jdtls', -- Java LSP, not in `servers` -- managed by nvim-jdtls's start_or_attach below
  'java-debug-adapter', -- jdtls bundle: enables debugging (see nvim-jdtls block)
  'java-test', -- jdtls bundle: enables test class/method runners (see nvim-jdtls block)
  'debugpy', -- Python debug adapter, used by nvim-dap-python further down (codelldb installs via mason-nvim-dap.nvim instead)
  'shfmt', -- bash formatter, used by conform (Section 10)
  'sql-formatter', -- SQL formatter, used by conform (Section 10) as 'sql_formatter'
  'prettierd', -- prettier daemon, preferred over plain prettier by conform (Section 10)
  'shellcheck', -- bash linter, used by nvim-lint (Section 18)
  'hadolint', -- Dockerfile linter, used by nvim-lint (Section 18)
  'js-debug-adapter', -- Node/Chrome debug adapter, used directly (no wrapper plugin) in Section 13
})

require('mason-tool-installer').setup { ensure_installed = ensure_installed }

-- Config for all of them; enable only the available ones (see the
-- `unmanaged` comment above). Mason's bin also counts as "present", in
-- case one of these ever enters the registry.
for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  local bin = unmanaged[name]
  if not bin or vim.fn.executable(bin) == 1 or vim.uv.fs_stat(vim.fs.joinpath(mason_bin_dir, bin)) then vim.lsp.enable(name) end
end

-- [[ C# via Roslyn ]]
-- Requires: the .NET SDK installed system-wide (`sudo pacman -S dotnet-sdk`
-- on Arch) so the `dotnet` command exists -- this is outside Mason/Neovim's
-- control and roslyn.nvim will just fail health checks without it.
-- roslyn.nvim manages its own vim.lsp.enable('roslyn') internally, so it's
-- intentionally NOT a key in the `servers` table above.
-- Lazy: the plugin only loads the first time you open a .cs file.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'cs',
  once = true,
  desc = 'Load roslyn.nvim',
  callback = function()
    vim.pack.add { gh 'seblyng/roslyn.nvim' }
    require('roslyn').setup {}
  end,
})
-- First time in a C# project: run `:MasonInstall roslyn`, then `:checkhealth roslyn`
-- to confirm dotnet + the server binary are both found.

-- [[ Lean 4: lean.nvim ]]
-- The officially recommended path for Lean 4: nvim-lspconfig does not
-- even ship a Lean 4 entry on purpose (only the obsolete 'lean3ls' from
-- Lean 3), because lean.nvim manages the whole server via elan/lake.
-- vim.g.lean_config is the new API (the old .setup() is deprecated and
-- the plugin auto-activates on opening .lean files). Requires 'elan'
-- installed (see :CheckExternalDeps) -- each project's toolchain is
-- resolved by the project's own lakefile/lean-toolchain.
-- Lazy: BufReadPre/BufNewFile *.lean fire BEFORE the buffer is read,
-- so the plugin is already loaded when FileType lean arrives and it
-- attaches to the first file too (with plain FileType you would miss it).
-- The tree-sitter-lean parser (community) is registered in Section 12.
-- Infoview: <localleader>i on a .lean with mappings = true.
vim.g.lean_config = { mappings = true }
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  pattern = '*.lean',
  once = true,
  desc = 'Load lean.nvim',
  callback = function() vim.pack.add { gh 'Julian/lean.nvim' } end,
})
