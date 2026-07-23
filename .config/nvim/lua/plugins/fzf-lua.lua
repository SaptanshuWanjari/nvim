return {
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    opts = function(_, opts)
      vim.api.nvim_create_autocmd("User", {
        pattern = "FzfLuaColorScheme",
        callback = function()
          local cs = vim.g.colors_name or ""
          if cs:match "tokyonight" then vim.cmd "packadd tokyonight.nvim" end
        end,
      })
      return opts
    end,
  },
}
