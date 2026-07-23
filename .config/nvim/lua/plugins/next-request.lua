return {
  "SaptanshuWanjari/next-request.nvim",
  opts = {
    base_url = "http://localhost:3000",
    route_style = "mustache",
    http_files = { "requests.http" },
    env_files = { ".env", ".env.local" },
    execution_client = "kulala",
    keymap = {
      enabled = true,
      lhs = "<leader>rq",
      mode = "n",
      desc = "Next request",
    },
    run_keymap = {
      enabled = true,
      lhs = "<leader>rr",
      mode = "n",
      desc = "Next request run",
    },
  },
  config = function(_, opts) require("next-request").setup(opts) end,
}
