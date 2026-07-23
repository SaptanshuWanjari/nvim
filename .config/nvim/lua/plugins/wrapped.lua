return {
  "aikhe/wrapped.nvim",
  dependencies = { "nvzone/volt" },
  cmd = { "WrappedNvim" },

  config = function()
    require("wrapped").setup {
      path = vim.fn.stdpath("config"),
      border = false,
      size = {
        width = 120,
        height = 40,
      },
      exclude_filetype = {
        ".gitmodules",
      },
      cap = {
        commits = 1000,
        plugins = 100,
        plugins_ever = 200,
        lines = 10000,
      },
    }
  end,
}
