return {
  {
    "nvim-telescope/telescope-live-grep-args.nvim",
    lazy = true,
    dependencies = {
      "nvim-telescope/telescope.nvim",
    },
  },
  {
    "otavioschwanck/telescope-cmdline-word.nvim",
    lazy = true,
    dependencies = {
      "nvim-telescope/telescope.nvim",
    },
    opts = function()
      local themes = require "telescope.themes"
      return {
        add_mappings = true,
        dont_use_ivy_theme = true,
        picker_options = themes.get_cursor {
          previewer = false,
          initial_mode = "insert",
          layout_config = {
            width = 0.35,
            height = 0.25,
          },
        },
      }
    end,
  },
}
