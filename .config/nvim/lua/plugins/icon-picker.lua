-- return {
--   "SaptanshuWanjari/icon-picker.nvim",
--   dependencies = {
--     "nvim-telescope/telescope.nvim",
--     "nvim-lua/plenary.nvim",
--   },
--   opts = {
--     command = "IconPicker",
--     keymaps = {
--       normal = "<leader>ii",
--       insert = "<C-g>i",
--     },
--     picker = {
--       toggle_source_key = "<C-t>",
--       notify_source_toggle = false,
--       stopinsert_on_open = true,
--       telescope = {},
--     },
--   },
--   config = function(_, opts) require("icon_picker").setup(opts) end,
-- }

return {
  "SaptanshuWanjari/icon-picker.nvim",
  cmd = { "IconPicker", "IconPickerDebug" },
  keys = {
    { "<leader>ii", "<cmd>IconPicker<cr>", mode = "n", desc = "Icon picker" },
    { "<C-g>i", "<cmd>IconPicker<cr>", mode = "i", desc = "Icon picker" },
  },
  dependencies = {
    {
      "folke/snacks.nvim",
      opts = {
        picker = { enabled = true },
        image = { enabled = true },
      },
    },
  },
  opts = {
    command = "IconPicker",
    debug_command = "IconPickerDebug",
    keymaps = {
      normal = "<leader>ii",
      insert = "<C-g>i",
    },
    picker = {
      ui = "snacks",
      toggle_source_key = "<C-t>",
      stopinsert_on_open = true,
      preview_cache_max_age = 60 * 60 * 24 * 7, -- 7 days; set 0 to disable cleanup
      snacks = {
        -- any snacks.nvim picker opts override
        -- layout = { preset = "default" },
      },
    },
  },
  config = function(_, opts) require("icon_picker").setup(opts) end,
}

-- return {
--   dir = "/home/saptanshu/MyFiles/Projects/Neovim-Plugins/icon-picker.nvim",
--   name = "icon-picker.nvim",
--   dependencies = {
--     {
--       "folke/snacks.nvim",
--       opts = {
--         picker = { enabled = true },
--       },
--     },
--   },
--   opts = {
--      debug_command = "IconPickerDebug",
--     keymaps = {
--       normal = "<leader>ii",
--       insert = "<C-g>i",
--     },
--
--     picker = {
--       ui = "snacks",
--       toggle_source_key = "<C-t>",
--       snacks = {},
--     },
--   },
-- }
