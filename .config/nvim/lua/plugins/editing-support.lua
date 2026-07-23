return {
  {
    "monaqa/dial.nvim",
    config = function()
      local augend = require "dial.augend"
      require("dial.config").augends:register_group {
        default = {
          -- Put full-date formats before integer augends so dates like
          -- 22/12/2026 are handled as dates instead of plain numbers.
          augend.date.alias["%Y/%m/%d"],
          augend.date.alias["%d/%m/%Y"],
          augend.date.alias["%m/%d/%Y"],
          augend.integer.alias.decimal,
          augend.integer.alias.hex,
          augend.constant.alias.bool,
          augend.semver.alias.semver,
          augend.date.new {
            pattern = "%B", -- titlecased month names
            default_kind = "day",
          },
          augend.constant.new {
            elements = {
              "january",
              "february",
              "march",
              "april",
              "may",
              "june",
              "july",
              "august",
              "september",
              "october",
              "november",
              "december",
            },
            word = true,
            cyclic = true,
          },
          augend.constant.new {
            elements = {
              "Monday",
              "Tuesday",
              "Wednesday",
              "Thursday",
              "Friday",
              "Saturday",
              "Sunday",
            },
            word = true,
            cyclic = true,
          },
          augend.constant.new {
            elements = {
              "monday",
              "tuesday",
              "wednesday",
              "thursday",
              "friday",
              "saturday",
              "sunday",
            },
            word = true,
            cyclic = true,
          },
          augend.case.new {
            types = { "camelCase", "PascalCase", "snake_case", "SCREAMING_SNAKE_CASE" },
          },
        },
      }
    end,
  },

  {
    "matze/vim-move",
    keys = {
      { "<A-j>", "<Plug>MoveLineDown", mode = "n", desc = "Move line down" },
      { "<A-k>", "<Plug>MoveLineUp", mode = "n", desc = "Move line up" },
      { "<A-h>", "<Plug>MoveCharLeft", mode = "n", desc = "Move char left" },
      { "<A-l>", "<Plug>MoveCharRight", mode = "n", desc = "Move char right" },

      { "<M-j>", "<Plug>MoveLineDown", mode = "n", desc = "Move line down" },
      { "<M-k>", "<Plug>MoveLineUp", mode = "n", desc = "Move line up" },
      { "<M-h>", "<Plug>MoveCharLeft", mode = "n", desc = "Move char left" },
      { "<M-l>", "<Plug>MoveCharRight", mode = "n", desc = "Move char right" },

      { "<A-j>", "<Plug>MoveBlockCountLinesDown", mode = "x", desc = "Move selection down" },
      { "<A-k>", "<Plug>MoveBlockCountLinesUp", mode = "x", desc = "Move selection up" },
      { "<A-h>", "<Plug>MoveBlockLeft", mode = "x", desc = "Move selection left" },
      { "<A-l>", "<Plug>MoveBlockRight", mode = "x", desc = "Move selection right" },

      { "<M-j>", "<Plug>MoveBlockCountLinesDown", mode = "x", desc = "Move selection down" },
      { "<M-k>", "<Plug>MoveBlockCountLinesUp", mode = "x", desc = "Move selection up" },
      { "<M-h>", "<Plug>MoveBlockLeft", mode = "x", desc = "Move selection left" },
      { "<M-l>", "<Plug>MoveBlockRight", mode = "x", desc = "Move selection right" },
    },
  },
}
