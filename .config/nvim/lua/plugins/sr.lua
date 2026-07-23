local prefix = "<leader>sr"

return {
  {
    "roobert/search-replace.nvim",
    opts = {
      default_replace_single_buffer_options = "gcI",
      default_replace_multi_buffer_options = "egcI",
    },
    keys = {
      -- NORMAL MODE
      { prefix .. "r", "<CMD>SearchReplaceSingleBufferOpen<CR>", desc = "Replace (open)" },
      { prefix .. "w", "<CMD>SearchReplaceSingleBufferCWord<CR>", desc = "Replace word" },
      { prefix .. "W", "<CMD>SearchReplaceSingleBufferCWORD<CR>", desc = "Replace WORD" },
      { prefix .. "e", "<CMD>SearchReplaceSingleBufferCExpr<CR>", desc = "Replace expr" },

      -- VISUAL MODE
      { prefix .. "r", "<CMD>SearchReplaceWithinVisualSelection<CR>", mode = "v", desc = "Replace selection" },
      { prefix .. "b", "<CMD>SearchReplaceSingleBufferVisualSelection<CR>", mode = "v", desc = "Replace in buffer (selection)" },
      { prefix .. "w", "<CMD>SearchReplaceWithinVisualSelectionCWord<CR>", mode = "v", desc = "Replace word (selection)" },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>sr", group = "Search & Replace", icon = "" },
      },
    },
  },

  {
    "MagicDuck/grug-far.nvim",
    keys = {
      {
        "<leader>srp",
        function()
          local grug = require("grug-far")
          local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
          grug.open({
            transient = true,
            prefills = {
              filesFilter = ext ~= "" and "*." .. ext or nil,
            },
          })
        end,
        mode = { "n", "v" },
        desc = "Project replace",
      },
    },
  },
}
