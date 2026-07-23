return {
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-ts-autotag").setup {
        opts = {
          enable_close = true,
          enable_rename = true,
          enable_close_on_slash = true,
        },
        per_filetype = {
          html = { enable_close = true, enable_rename = true },
          xml = { enable_close = true, enable_rename = true },
          javascriptreact = { enable_close = true, enable_rename = true },
          typescriptreact = { enable_close = true, enable_rename = true },
          jsx = { enable_close = true, enable_rename = true },
          tsx = { enable_close = true, enable_rename = true },
        },
      }
    end,
  },
}
