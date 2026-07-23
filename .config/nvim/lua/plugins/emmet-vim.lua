return {
  {
    "mattn/emmet-vim",
    event = "VeryLazy",
    ft = { "html", "css", "javascriptreact", "typescriptreact" },

    config = function()
      local group = vim.api.nvim_create_augroup("emmet_ctrl_l_filetypes", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = { "html", "css", "javascriptreact", "typescriptreact" },
        callback = function(args)
          vim.keymap.set("i", "<C-l>", "<Plug>(emmet-expand-abbr)", {
            buffer = args.buf,
            silent = true,
            desc = "Emmet expand abbreviation",
          })
        end,
      })

      vim.g.user_emmet_settings = {
        javascriptreact = {
          extends = "html",
        },
        typescriptreact = {
          extends = "html",
        },
      }
    end,
  },
}
