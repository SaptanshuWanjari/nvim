return {
  "barrett-ruth/live-server.nvim",
  build = "pnpm add -g live-server", -- Optional globally managed tool backup
  config = function()
    require("live-server").setup {
      port = 5500,
      browser = "default",
    }
  end,
  keys = {
    { "<leader>ls", "<cmd>LiveServerStart<CR>", desc = "Start Live Server" },
    { "<leader>lx", "<cmd>LiveServerStop<CR>", desc = "Stop Live Server" },
    { "<leader>lt", "<cmd>LiveServerToggle<CR>", desc = "Toggle Live Server" },
  },
}
