return {
  "David-Kunz/gen.nvim",
  config = function()
    require("gen").setup {
      model = "qwen2.5-coder:7b",
      host = "localhost",
      port = "11434",
      display_mode = "split",
      show_prompt = false,
      show_model = true,
      no_auto_close = false,
    }

    vim.keymap.set({ "n", "v" }, "<leader>ai", ":Gen<CR>", {
      noremap = true,
      silent = true,
      desc = "Gen.nvim",
    })
  end,
}
