if true then return {} end -- switched to astrocommunity.bars-and-lines.lualine-nvim

return {
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },

    config = function()
      local palette = {
        fg = "#c0caf5",
        dim = "#7a88cf",
        accent = "#7dcfff",
        warn = "#e0af68",
        error = "#f7768e",
        success = "#9ece6a",
        bg_soft = "#1f2335",
      }

      local function mode_bg()
        local mode = vim.fn.mode(1)
        if mode:find "^i" then return palette.success end
        if mode:find "^[vV\22]" then return palette.warn end
        if mode:find "^R" then return palette.error end
        if mode:find "^c" then return palette.warn end
        return palette.accent
      end

      local transparent_theme = {
        normal = {
          a = { fg = palette.bg_soft, bg = palette.accent, gui = "bold" },
          b = { fg = palette.fg, bg = "NONE" },
          c = { fg = palette.dim, bg = "NONE" },
        },
        insert = {
          a = { fg = palette.bg_soft, bg = palette.success, gui = "bold" },
          b = { fg = palette.fg, bg = "NONE" },
          c = { fg = palette.dim, bg = "NONE" },
        },
        visual = {
          a = { fg = palette.bg_soft, bg = palette.warn, gui = "bold" },
          b = { fg = palette.fg, bg = "NONE" },
          c = { fg = palette.dim, bg = "NONE" },
        },
        replace = {
          a = { fg = palette.bg_soft, bg = palette.error, gui = "bold" },
          b = { fg = palette.fg, bg = "NONE" },
          c = { fg = palette.dim, bg = "NONE" },
        },
        command = {
          a = { fg = palette.bg_soft, bg = palette.warn, gui = "bold" },
          b = { fg = palette.fg, bg = "NONE" },
          c = { fg = palette.dim, bg = "NONE" },
        },
        inactive = {
          a = { fg = palette.dim, bg = "NONE" },
          b = { fg = palette.dim, bg = "NONE" },
          c = { fg = palette.dim, bg = "NONE" },
        },
      }

      local config = {
        options = {
          icons_enabled = true,
          theme = transparent_theme,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
          disabled_filetypes = {
            statusline = {},
            winbar = {},
          },
          ignore_focus = {},
          always_divide_middle = true,
          always_show_tabline = true,
          globalstatus = false,
          refresh = {
            statusline = 1000,
            tabline = 1000,
            winbar = 1000,
            refresh_time = 16,
            events = {
              "WinEnter",
              "BufEnter",
              "BufWritePost",
              "SessionLoadPost",
              "FileChangedShellPost",
              "VimResized",
              "Filetype",
              "ColorScheme",
              "CursorMoved",
              "CursorMovedI",
              "ModeChanged",
            },
          },
        },

        sections = {
          lualine_a = {
            {
              "mode",
              padding = { left = 1, right = 1 },
              color = function() return { fg = palette.bg_soft, bg = mode_bg(), gui = "bold" } end,
            },
          },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { "filename" },
          lualine_x = { "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = {
            {
              "location",
              padding = { left = 1, right = 1 },
              color = { fg = palette.accent, bg = palette.bg_soft, gui = "bold" },
            },
          },
        },

        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { "filename" },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },

        tabline = {
          lualine_a = {
            {
              "buffers",
              mode = 2,
              max_length = vim.o.columns * 2 / 3,
              use_mode_colors = true,
              buffers_color = {
                active = { fg = palette.fg, bg = palette.bg_soft, gui = "bold" },
                inactive = { fg = palette.dim, bg = "NONE" },
                modified_active = { fg = palette.warn, bg = palette.bg_soft, gui = "bold" },
                modified_inactive = { fg = palette.warn, bg = "NONE" },
              },
              symbols = {
                modified = " ●",
                alternate_file = "",
                directory = "󰉋",
              },
            },
          },
          lualine_z = {
            {
              "tabs",
              tabs_color = {
                active = { fg = palette.fg, bg = palette.bg_soft, gui = "bold" },
                inactive = { fg = palette.dim, bg = "NONE" },
              },
            },
          },
        },
        winbar = {},
        inactive_winbar = {},
        extensions = {},
      }

      require("lualine").setup(config)

      -- Re-apply lualine after colors/highlight resets (transparent.nvim/colorscheme switches).
      vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter", "UIEnter", "User" }, {
        callback = function(args)
          if args.event ~= "User" or args.match == "TransparentClear" or args.match == "TransparentToggle" then
            pcall(require("lualine").setup, config)
            pcall(require("lualine").refresh)
          end
        end,
      })
    end,
  },
}
