require('global')

require('vimrc').setup({ path = '/rc/vimrc' })
require('keymap').setup()

if (vim.fn.IsPlugged('nvim-lspconfig') ~= 1) then
  return
end

require('lsp.handler').setup()

require('plugins.init').setup()

require('plugins.lsp.init').setup({
  -- https://github.com/neovim/nvim-lspconfig/blob/master/doc/server_configurations.md --
  servers = {
    -- All filetypes
    efm = {},
    typos_lsp = {
      init_options = {
        diagnosticSeverity = "Hint"
      }
    },
    -- Go
    gopls = {
      -- init_options = {
      --   symbolScope = 'workspace',
      -- },
      -- staticcheck = true,
      -- gofumpt = true,
      -- analyses = {
      --   unusedparams = false,
      -- },
      -- env = {
      --   GOEXPERIMENT = "rangefunc",
      -- },
    },
    golangci_lint_ls = {
      -- cmd = { "golangci-lint-langserver", "-debug" },
      init_options = {
        -- command = { "golangci-lint", "run", "--allow-parallel-runners", "--out-format", "json" },
        command = {
          "golangci-lint",
          "run",
          "--output.json.path",
          "stdout",
          "--show-stats=false",
          "--allow-parallel-runners",
          "--issues-exit-code=1",
        }
      },
      -- Use the golangci-lint version pinned by the repository if tools/golangci-lint/go.mod exists.
      before_init = function(_, config)
        local root = config.root_dir and vim.fs.root(config.root_dir, ".git")
        local modfile = root and root .. "/tools/golangci-lint/go.mod"
        if modfile and vim.uv.fs_stat(modfile) then
          config.init_options.command = vim.list_extend(
            { "go", "tool", "-modfile=" .. modfile },
            config.init_options.command
          )
        end
      end,
    },
    -- GraphQL
    graphql = {},
    -- Kotlin
    kotlin_language_server = {},
    -- TypeScript
    -- https://github.com/neovim/nvim-lspconfig/pull/3232
    -- tsserver = {},
    vtsls = {},
    biome = {},
    tailwindcss = {},
    -- Bash
    bashls = {},
    -- Lua
    lua_ls = {
      settings = {
        Lua = {
          diagnostics = {
            globals = { 'vim' },
          },
        },
      },
    },
    -- Markdown
    marksman = {},
    -- Rust
    rust_analyzer = {},
    -- Protocol Buffers
    -- bufls = {},
    -- YAML
    yamlls = {},
    -- Vim
    vimls = {},
  }
})

require('plugins.lsp.keymap').setup()
require('plugins.nvim-treesitter').setup()
require('plugins.telescope').setup()
require('plugins.neo-tree').setup()
require('plugins.comment').setup()
-- require('plugins.copilot_config').setup()
-- require('plugins.avante').setup()
-- require('plugins.codecompanion').setup()
-- require('claudecode').setup()
--
local local_config = vim.fn.stdpath("config") .. "/local.lua"
if vim.fn.filereadable(local_config) == 1 then
  dofile(local_config)
end
