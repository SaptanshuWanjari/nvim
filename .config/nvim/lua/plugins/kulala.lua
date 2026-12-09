return {
  {
    "mistweaverco/kulala.nvim",
    keys = {
      { "<leader>ms", desc = "Send request" },
      { "<leader>ma", desc = "Send all requests" },
      { "<leader>mb", desc = "Open scratchpad" },
    },
    ft = { "http", "rest" },
    opts = {
      global_keymaps = true,
      global_keymaps_prefix = "<leader>m",
      kulala_keymaps_prefix = "",
      timeout = 180000,
    },
  },
}
