if true then return {} end -- migrated to astrocommunity.register.nvim-neoclip-lua

return {
  "AckslD/nvim-neoclip.lua",
  dependencies = {
    { "nvim-telescope/telescope.nvim" },
  },
  config = function()
    require("neoclip").setup()
  end,
}
