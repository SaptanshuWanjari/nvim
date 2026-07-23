return {
  {
    "nvim-telescope/telescope.nvim",
    opts = function(_, opts)
      opts.preview = opts.preview or {}
      -- Telescope 0.1.x uses a removed nvim-treesitter API on Neovim 0.12.
      -- Disable TS preview highlighting to prevent `ft_to_lang` runtime errors.
      opts.preview.treesitter = { enable = false }
    end,
  },
}
