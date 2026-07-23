return { -- Full mini.nvim library
  {
    "nvim-mini/mini.nvim",
    version = false,
    event = "VeryLazy",
    config = function()
      -- mini ai (additional text objects)
      require("mini.ai").setup()

      -- mini pairs (auto-close brackets, quotes, etc.)
      -- require("mini.surround").setup()

      -- mini operators (add more text objects)
      require("mini.operators").setup()

      -- mini files (file explorer)
      require("mini.files").setup()

      vim.keymap.set("n", "<leader>em", function() require("mini.files").open() end, {
        desc = "Mini Files",
      })

      -- Surround
      require("mini.surround").setup {
        mappings = {
          add = "sa",
          delete = "ds",
          find = "sf",
          find_left = "sF",
          highlight = "sh",
          replace = "sr",
          update_n_lines = "sn",
          suffix_last = "l",
          suffix_next = "n",
        },

        n_lines = 20,
        search_method = "cover",
        silent = false,

        custom_surroundings = {
          t = {
            output = function()
              return {
                left = "try {\n",
                right = "\n} catch (error) {\n  console.error(error)\n  throw error\n}",
              }
            end,
          },

          i = {
            output = function()
              return {
                left = "if () {\n",
                right = "\n}",
              }
            end,
          },

          e = {
            output = function()
              return {
                left = "if () {\n",
                right = "\n} else {\n\n}",
              }
            end,
          },

          f = {
            output = function()
              return {
                left = "for () {\n",
                right = "\n}",
              }
            end,
          },

          w = {
            output = function()
              return {
                left = "while () {\n",
                right = "\n}",
              }
            end,
          },

          a = {
            output = function()
              return {
                left = "async () => {\n",
                right = "\n}",
              }
            end,
          },

          p = {
            output = function()
              return {
                left = "Promise.all([\n",
                right = "\n])",
              }
            end,
          },
          l = {
            output = { left = "console.log(", right = ")" },
          },

          r = {
            output = { left = "return ", right = "" },
          },

          n = {
            output = { left = "await ", right = "" },
          },

          c = {
            output = { left = "/* ", right = " */" },
          },
        },
      }
      -- Splitjoin
      local splitjoin = require "mini.splitjoin"
      splitjoin.setup {
        mappings = {
          toggle = "",
        },
      }

      -- Clue - show key sequence hints
      -- Only use for non-leader keys to avoid conflict with which-key
      local miniclue = require "mini.clue"
      miniclue.setup {
        triggers = { -- g prefix
          {
            mode = "n",
            keys = "g",
          }, -- z prefix (folding)
          {
            mode = "n",
            keys = "z",
          }, -- [ prefix (prev)
          {
            mode = "n",
            keys = "[",
          }, -- ] prefix (next)
          {
            mode = "n",
            keys = "]",
          }, -- c (change) operator
          {
            mode = "n",
            keys = "c",
          }, -- d (delete) operator
          {
            mode = "n",
            keys = "d",
          }, -- y (yank) operator
          {
            mode = "n",
            keys = "y",
          }, -- m (marks)
          {
            mode = "n",
            keys = "m",
          },
        },
        clues = {
          {
            mode = "n",
            keys = "g",
            hide = 0,
          },
          {
            mode = "n",
            keys = "z",
            hide = 0,
          },
          {
            mode = "n",
            keys = "[",
            hide = 0,
          },
          {
            mode = "n",
            keys = "]",
            hide = 0,
          },
          {
            mode = "n",
            keys = "c",
            hide = 0,
          },
          {
            mode = "n",
            keys = "d",
            hide = 0,
          },
          {
            mode = "n",
            keys = "y",
            hide = 0,
          },
          {
            mode = "n",
            keys = "m",
            hide = 0,
          }, -- Built-in generators
          miniclue.gen_clues.z(), -- z folding
          miniclue.gen_clues.g(), -- goto
          miniclue.gen_clues.square_brackets(), -- [ and ]
          miniclue.gen_clues.marks(), -- m marks
        },
        window = {
          config = {
            border = "rounded",
          },
        },
      }
      -- Keep native macro behavior for playback/repeat.
      pcall(vim.keymap.del, "n", "@")
      pcall(vim.keymap.del, "n", "Q")

      -- Keymaps
      vim.keymap.set("n", "<leader>un", function()
        local ok_telescope, telescope = pcall(require, "telescope")
        if ok_telescope and pcall(telescope.load_extension, "noice") then
          local ok_themes, themes = pcall(require, "telescope.themes")
          local opts = ok_themes and themes.get_ivy() or {}
          telescope.extensions.noice.noice(opts)
          return
        end
        require("noice").cmd "history"
      end, {
        desc = "Show notification history",
      })

      vim.keymap.set({ "n", "x" }, "sj", function() splitjoin.join() end, {
        desc = "Join arguments",
      })
      vim.keymap.set({ "n", "x" }, "sk", function() splitjoin.split() end, {
        desc = "Split arguments",
      })
    end,
  },
}
