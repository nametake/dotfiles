local Plugin = {}

if not pcall(require, 'nvim-treesitter') then
  Plugin.setup = function() end
  return Plugin
end

Plugin.setup_master_ver = function()
  ---@diagnostic disable-next-line: missing-fields
  require 'nvim-treesitter.configs'.setup({
    ensure_installed = "all",
    ignore_install = { "phpdoc", "ipkg", "ocamllex", "latex", "scfg", "mlir", "teal", "swift", "unison", "verilog" },
    highlight = {
      enable = true, -- false will disable the whole extension
      -- disable = { "html" },
      additional_vim_regex_highlighting = false,
    },
    indent = {
      enable = true,
    },
  })

  local parser_config = require "nvim-treesitter.parsers".get_parser_configs()
  ---@diagnostic disable-next-line: inject-field
  parser_config.bruno = {
    install_info = {
      url = "https://github.com/Scalamando/tree-sitter-bruno",
      files = { 'src/parser.c', 'src/scanner.c' },
      branch = "main", -- default branch in case of git repo if different from master
      -- generate_requires_npm = true,          -- if stand-alone parser without npm dependencies
      -- requires_generate_from_grammar = true, -- if folder contains pre-generated src/parser.c
    },
    filetype = "bruno",
  }

  require 'treesitter-context'.setup({
    enable = true,            -- Enable this plugin (Can be enabled/disabled later via commands)
    max_lines = 0,            -- How many lines the window should span. Values <= 0 mean no limit.
    min_window_height = 0,    -- Minimum editor window height to enable context. Values <= 0 mean no limit.
    line_numbers = true,
    multiline_threshold = 20, -- Maximum number of lines to show for a single context
    trim_scope = 'outer',     -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
    mode = 'cursor',          -- Line used to calculate context. Choices: 'cursor', 'topline'
    -- Separator between context and content. Should be a single character string, like '-'.
    -- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
    separator = nil,
    zindex = 20,     -- The Z-index of the context window
    on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
  })

  require('nvim-ts-autotag').setup()

  vim.wo.foldmethod = 'expr'
  vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
end

Plugin.setup = function()
  require("nvim-treesitter").setup()

  -- print(require('nvim-treesitter.config').get_install_dir())

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("vim-treesitter-start", {}),
    callback = function()
      pcall(vim.treesitter.start)
      vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
      vim.wo[0][0].foldmethod = 'expr'
    end,
  })

  vim.api.nvim_create_autocmd('User', {
    pattern = 'TSUpdate',
    callback = function()
      require('nvim-treesitter.parsers').bruno = {
        install_info = {
          url = 'https://github.com/Scalamando/tree-sitter-bruno',
        },
      }
    end
  })

  -- Remove installed parsers that nvim-treesitter no longer supports (:TSUninstall skips them)
  vim.api.nvim_create_user_command('TSClean', function()
    local config = require('nvim-treesitter.config')
    local available = config.get_available()
    local site = vim.fs.dirname(config.get_install_dir('parser'))
    local removed = {}

    for _, lang in ipairs(config.get_installed()) do
      if not vim.list_contains(available, lang) then
        vim.fn.delete(vim.fs.joinpath(site, 'parser', lang .. '.so'))
        vim.fn.delete(vim.fs.joinpath(site, 'parser-info', lang .. '.revision'))
        vim.fn.delete(vim.fs.joinpath(site, 'queries', lang), 'rf')
        table.insert(removed, lang)
      end
    end

    print(#removed > 0 and 'Removed: ' .. table.concat(removed, ', ') or 'Nothing to remove')
  end, {})

  require 'treesitter-context'.setup({
    enable = true,            -- Enable this plugin (Can be enabled/disabled later via commands)
    max_lines = 0,            -- How many lines the window should span. Values <= 0 mean no limit.
    min_window_height = 0,    -- Minimum editor window height to enable context. Values <= 0 mean no limit.
    line_numbers = true,
    multiline_threshold = 20, -- Maximum number of lines to show for a single context
    trim_scope = 'outer',     -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
    mode = 'cursor',          -- Line used to calculate context. Choices: 'cursor', 'topline'
    -- Separator between context and content. Should be a single character string, like '-'.
    -- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
    separator = nil,
    zindex = 20,     -- The Z-index of the context window
    on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
  })

  require('nvim-ts-autotag').setup()

  -- nvim-treesitter/nvim-treesitter-textobjects
  vim.g.no_plugin_maps = true

  -- andymass/vim-matchup
  vim.g.matchup_matchparen_offscreen = { method = "status_manual" }
  vim.g.matchup_treesitter_enable_quotes = true
  vim.g.matchup_treesitter_disable_virtual_text = true
  vim.g.matchup_treesitter_include_match_words = true
end

return Plugin
