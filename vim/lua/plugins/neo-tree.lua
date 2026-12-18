local Plugin = {}

if not pcall(require, 'neo-tree') then
  Plugin.setup = function() end
  return Plugin
end

-- Cursor positions of the windows just before neo-tree opens a file
local tag_from_by_win = {}

Plugin.setup = function()
  --- @diagnostic disable-next-line:redundant-parameter
  require("neo-tree").setup({
    use_default_mappings = false,
    use_popups_for_input = false,
    -- Push the position before opening a file onto the tag stack so <C-t> returns to it
    event_handlers = {
      {
        event = "file_open_requested",
        handler = function()
          tag_from_by_win = {}
          for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            local bufnr = vim.api.nvim_win_get_buf(winid)
            if vim.bo[bufnr].filetype ~= "neo-tree" then
              local cursor = vim.api.nvim_win_get_cursor(winid)
              tag_from_by_win[winid] = { bufnr, cursor[1], cursor[2] + 1, 0 }
            end
          end
        end,
      },
      {
        event = "file_opened",
        handler = function(path)
          local winid = vim.api.nvim_get_current_win()
          local from = tag_from_by_win[winid]
          tag_from_by_win = {}
          if from == nil or from[1] == vim.api.nvim_get_current_buf() then
            return
          end
          vim.fn.settagstack(winid, {
            items = { { tagname = vim.fn.fnamemodify(path, ":t"), from = from } },
          }, "t")
        end,
      },
    },
    default_component_configs = {
      name = {
        use_git_status_colors = true,
        highlight = "NeoTreeFileName",
      },
    },
    renderers = {
      file = {
        { "name",      use_git_status_colors = true },
        { "git_status" },
      },
      directory = {
        { "name",      use_git_status_colors = true },
        { "git_status" },
      },
    },
    window = {
      width = 48,
      mappings = {
        -- ["<space>"] = {
        --   "toggle_node",
        --   nowait = false, -- disable `nowait` if you have existing combos starting with this char that you want to use
        -- },
        -- ["<2-LeftMouse>"] = "open",
        -- ["<cr>"] = "open",
        -- ["<esc>"] = "cancel", -- close preview or floating neo-tree window
        -- ["P"] = { "toggle_preview", config = { use_float = true, use_image_nvim = true } },
        -- Read `# Preview Mode` for more information
        -- ["l"] = "focus_preview",
        -- ["S"] = "open_split",
        -- ["s"] = "open_vsplit",
        -- ["S"] = "split_with_window_picker",
        -- ["s"] = "vsplit_with_window_picker",
        -- ["t"] = "open_tabnew",
        -- ["<cr>"] = "open_drop",
        -- ["t"] = "open_tab_drop",
        -- ["w"] = "open_with_window_picker",
        --["P"] = "toggle_preview", -- enter preview mode, which shows the current node without focusing
        -- ["C"] = "close_node",
        -- ['C'] = 'close_all_subnodes',
        -- ["z"] = "close_all_nodes",
        --["Z"] = "expand_all_nodes",
        --["Z"] = "expand_all_subnodes",
        -- ["a"] = {
        --   "add",
        --   -- this command supports BASH style brace expansion ("x{a,b,c}" -> xa,xb,xc). see `:h neo-tree-file-actions` for details
        --   -- some commands may take optional config options, see `:h neo-tree-mappings` for details
        --   config = {
        --     show_path = "none", -- "none", "relative", "absolute"
        --   },
        -- },
        -- ["A"] = "add_directory", -- also accepts the optional config.show_path option like "add". this also supports BASH style brace expansion.
        -- ["d"] = "delete",
        -- ["r"] = "rename",
        -- ["b"] = "rename_basename",
        -- ["y"] = "copy_to_clipboard",
        -- ["x"] = "cut_to_clipboard",
        -- ["p"] = "paste_from_clipboard",
        -- ["c"] = "copy", -- takes text input for destination, also accepts the optional config.show_path option like "add":
        -- ["c"] = {
        --  "copy",
        --  config = {
        --    show_path = "none" -- "none", "relative", "absolute"
        --  }
        --}
        -- ["m"] = "move", -- takes text input for destination, also accepts the optional config.show_path option like "add".
        -- ["q"] = "close_window",
        -- ["R"] = "refresh",
        -- ["<"] = "prev_source",
        -- [">"] = "next_source",
        -- ["i"] = "show_file_details",
        -- ["i"] = {
        --   "show_file_details",
        --   -- format strings of the timestamps shown for date created and last modified (see `:h os.date()`)
        --   -- both options accept a string or a function that takes in the date in seconds and returns a string to display
        --   -- config = {
        --   --   created_format = "%Y-%m-%d %I:%M %p",
        --   --   modified_format = "relative", -- equivalent to the line below
        --   --   modified_format = function(seconds) return require('neo-tree.utils').relative_date(seconds) end
        --   -- }
        -- },
        --

        ["?"] = "show_help",

        ["<CR>"] = "open",
        ["o"] = "open",

        ["<esc>"] = "cancel",
        ["<C-c>"] = "cancel",

        ["<C-s>"] = "open_split",
        ["<C-v>"] = "open_vsplit",

        -- nodes
        ["l"] = "open",
        ["x"] = "close_node",
        ["h"] = "close_node",
        ["X"] = "close_all_subnodes",

        -- files
        ["ma"] = "add",
        ["md"] = "delete",
        ["mr"] = "rename",
        ["mc"] = { "copy", config = { show_path = "absolute" } },
        ["mm"] = { "move", config = { show_path = "absolute" } },
        -- https://github.com/nvim-neo-tree/neo-tree.nvim/issues/597
        ["mp"] = function(state)
          local node = state.tree:get_node()
          -- relative path
          local content = node.path:gsub(state.path, ""):sub(2)
          print("Copied to clipboard: " .. content)
          vim.fn.setreg('"', content)
          vim.fn.setreg("1", content)
          vim.fn.setreg("+", content)
        end,
        ["mP"] = function(state)
          local node = state.tree:get_node()
          -- absolute path
          local content = node.path
          print("Copied to clipboard: " .. content)
          vim.fn.setreg('"', content)
          vim.fn.setreg("1", content)
          vim.fn.setreg("+", content)
        end,

        ["q"] = "close_window",
        ["R"] = "refresh",
      },
    },
    filesystem = {
      follow_current_file = {
        enabled = true,
        -- leave_dirs_open = false,
      },
      window = {
        mappings = {
          -- ["<bs>"] = "navigate_up",
          -- ["."] = "set_root",
          -- ["H"] = "toggle_hidden",
          -- ["/"] = "fuzzy_finder",
          -- ["D"] = "fuzzy_finder_directory",
          -- ["#"] = "fuzzy_sorter", -- fuzzy sorting using the fzy algorithm
          -- ["D"] = "fuzzy_sorter_directory",
          -- ["f"] = "filter_on_submit",
          -- ["<c-x>"] = "clear_filter",
          -- ["[g"] = "prev_git_modified",
          -- ["]g"] = "next_git_modified",
          -- ["o"] = {
          --   "show_help",
          --   nowait = false,
          --   config = { title = "Order by", prefix_key = "o" },
          -- },
          -- ["oc"] = { "order_by_created", nowait = false },
          -- ["od"] = { "order_by_diagnostics", nowait = false },
          -- ["og"] = { "order_by_git_status", nowait = false },
          -- ["om"] = { "order_by_modified", nowait = false },
          -- ["on"] = { "order_by_name", nowait = false },
          -- ["os"] = { "order_by_size", nowait = false },
          -- ["ot"] = { "order_by_type", nowait = false },
          -- ['<key>'] = function(state) ... end,

          ["I"] = "toggle_hidden",
          ["[c"] = "prev_git_modified",
          ["]c"] = "next_git_modified",
        },
      },
    },
  })
end

return Plugin
