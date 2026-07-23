-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroUI provides the basis for configuring the AstroNvim User Interface
-- Configuration documentation can be found with `:h astroui`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astroui",
  ---@type AstroUIOpts
  opts = {
    -- do not hardcode colorscheme here; persisted theme loader handles this
    colorscheme = nil,
    -- Configure core features of AstroNvim User Interface
    features = {
      winbar = false,
      breadcrumbs = false,
    },
    -- AstroUI allows you to easily modify highlight groups easily for any and all colorschemes
    highlights = {
      -- set highlights for all themes
      -- use a function override to let us use lua to retrieve
      -- colors from highlight group there is no default table
      -- so we don't need to put a parameter for this function
      init = function()
        local get_hlgroup = require("astroui").get_hlgroup
        -- get highlights from highlight groups
        local bg = get_hlgroup("Normal").bg
        local bg_alt = get_hlgroup("Visual").bg
        local green = get_hlgroup("String").fg
        local red = get_hlgroup("Error").fg
        -- return a table of highlights for snacks.picker based on
        -- colors retrieved from highlight groups
        return {
          SnacksPickerBorder = { fg = bg_alt, bg = bg },
          SnacksPicker = { bg = bg },
          SnacksPickerPreviewBorder = { fg = bg, bg = bg },
          SnacksPickerPreview = { bg = bg },
          SnacksPickerPreviewTitle = { fg = bg, bg = green },
          SnacksPickerBoxBorder = { fg = bg, bg = bg },
          SnacksPickerInputBorder = { fg = bg, bg = bg },
          SnacksPickerInputSearch = { fg = red, bg = bg },
          SnacksPickerListBorder = { fg = bg, bg = bg },
          SnacksPickerList = { bg = bg },
          SnacksPickerListTitle = { fg = bg, bg = bg },

          -- Enforce transparent backgrounds for separators
          WinSeparator = { fg = "NONE", bg = "NONE" },
          NeoTreeWinSeparator = { fg = "NONE", bg = "NONE" },

          -- Enforce transparent backgrounds for NeoTree Tabs
          NeoTreeTabInactive = { bg = "NONE" },
          NeoTreeTabActive = { bg = "NONE" },
          NeoTreeTabSeparatorInactive = { fg = "NONE", bg = "NONE" },
          NeoTreeTabSeparatorActive = { fg = "NONE", bg = "NONE" },

          -- Enforce transparent backgrounds for folding and signs
          FoldColumn = { bg = "NONE" },
          SignColumn = { bg = "NONE" },
          CursorLineFold = { bg = "NONE" },

          -- UFO folding highlights (if used)
          UfoFoldedBg = { bg = "NONE" },
          UfoCursorFoldedLine = { bg = "NONE" },
        }
      end,
    },
    colors = {
      init = function()
        return {
          tabline_bg = "NONE",
          buffer_bg = "NONE",
          buffer_active_bg = "NONE",
          buffer_visible_bg = "NONE",
        }
      end,
    },
    -- Icons can be configured throughout the interface
    icons = {
      -- configure the loading of the lsp in the status line
      LSPLoading1 = "⠋",
      LSPLoading2 = "⠙",
      LSPLoading3 = "⠹",
      LSPLoading4 = "⠸",
      LSPLoading5 = "⠼",
      LSPLoading6 = "⠴",
      LSPLoading7 = "⠦",
      LSPLoading8 = "⠧",
      LSPLoading9 = "⠇",
      LSPLoading10 = "⠏",
    },
  },
}
