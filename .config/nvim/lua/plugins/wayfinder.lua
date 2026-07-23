return {
  {
    "error311/wayfinder.nvim",
    cmd = "Wayfinder",
    keys = {
      {
        "<leader>ww",
        function() require("wayfinder").open() end,
        desc = "Wayfinder (symbol/file context)",
      },
    },
    opts = {
      layout = {
        width = 0.88,
        height = 0.72,
      },
    },
    config = function(_, opts) require("wayfinder").setup(opts) end,
  },
}
