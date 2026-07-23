---@type LazySpec
return {
  {
    "OXY2DEV/helpview.nvim",
    lazy = true,
    ft = "help",
    cmd = { "Help", "H", "Helpview" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      opts = function(_, opts)
        if opts.ensure_installed ~= "all" then
          opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, { "vimdoc" })
        end
      end,
    },
    init = function()
      -- Route :h / :help to the Helpview wrapper command for consistent UI.
      vim.cmd [[cnoreabbrev <expr> h (getcmdtype() ==# ':' && getcmdline() ==# 'h' ? 'Help' : 'h')]]
      vim.cmd [[cnoreabbrev <expr> help (getcmdtype() ==# ':' && getcmdline() ==# 'help' ? 'Help' : 'help')]]

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "help",
        desc = "Clean help window UI",
        callback = function()
          vim.opt_local.number = false
          vim.opt_local.relativenumber = false
          vim.opt_local.signcolumn = "no"
          vim.opt_local.foldcolumn = "0"
          vim.opt_local.statuscolumn = ""
          vim.opt_local.wrap = false
          vim.opt_local.list = false
          vim.opt_local.colorcolumn = ""
        end,
      })
    end,
    opts = {
      preview = {
        icon_provider = "mini",
        preview_winopts = {
          split = "below",
          height = 0.42,
        },
      },
      vimdoc = {
        horizontal_rules = {
          parts = {
            {
              type = "repeating",
              repeat_amount = function(buffer)
                return math.ceil((vim.bo[buffer].tw - 3) / 2)
              end,
              text = "─",
              hl = {
                "HelpviewGradient1", "HelpviewGradient1",
                "HelpviewGradient2", "HelpviewGradient2",
                "HelpviewGradient3", "HelpviewGradient3",
                "HelpviewGradient4", "HelpviewGradient4",
                "HelpviewGradient5", "HelpviewGradient5",
                "HelpviewGradient6", "HelpviewGradient6",
                "HelpviewGradient7", "HelpviewGradient7",
                "HelpviewGradient8", "HelpviewGradient8",
                "HelpviewGradient8", "HelpviewGradient8",
              },
            },
            {
              type = "text",
              text = " ◆ ",
            },
            {
              type = "repeating",
              repeat_amount = function(buffer)
                return math.floor((vim.bo[buffer].tw - 3) / 2)
              end,
              direction = "right",
              text = "─",
              hl = {
                "HelpviewGradient1", "HelpviewGradient1",
                "HelpviewGradient2", "HelpviewGradient2",
                "HelpviewGradient3", "HelpviewGradient3",
                "HelpviewGradient4", "HelpviewGradient4",
                "HelpviewGradient5", "HelpviewGradient5",
                "HelpviewGradient6", "HelpviewGradient6",
                "HelpviewGradient7", "HelpviewGradient7",
                "HelpviewGradient8", "HelpviewGradient8",
                "HelpviewGradient8", "HelpviewGradient8",
              },
            },
          },
        },
      },
    },
  },
}
