return {
  "srackham/digraph-picker.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
  },
  version = "*", -- Install latest tagged version
  keys = {
    {
      "<C-k><C-k>",
      function() require("digraph-picker").insert_digraph() end,
      mode = { "i", "n" },
      desc = "Digraph picker",
    },
  },
  config = function()
    local picker = require "digraph-picker"
    picker.setup()
    vim.keymap.set(
      { "i", "n" },
      "<C-k><C-k>",
      picker.insert_digraph,
      { noremap = true, silent = true, desc = "Digraph picker" }
    )
  end,
}
