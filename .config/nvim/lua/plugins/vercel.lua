return {
  "nvim-telescope/telescope.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "Vercel", "VercelDeployments" },
  config = function()
    local vercel = require("configs.vercel")
    vercel.setup()

    if vim.fn.exists(":VercelDeployments") == 0 then
      vim.api.nvim_create_user_command("VercelDeployments", function()
        vercel.pick_deployment()
      end, { desc = "Open Vercel deployments picker" })
    end
  end,
}
