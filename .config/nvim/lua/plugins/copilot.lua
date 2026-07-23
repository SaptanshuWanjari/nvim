return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  event = "InsertEnter",
  config = function()
    require("copilot").setup {
      filetypes = {
        markdown = true,
      },
      suggestion = {
        enabled = true,
        auto_trigger = true,
        hide_during_completion = true,
        debounce = 15,
        trigger_on_accept = true,
        keymap = {
          accept = false,
          accept_word = false,
          accept_line = false,
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
        },
      },
      panel = {
        enabled = true,
        auto_refresh = false,
        keymap = {
          jump_prev = "[[",
          jump_next = "]]",
          accept = "<CR>",
          refresh = "gr",
          open = "<M-CR>",
        },
        layout = {
          position = "bottom",
          ratio = 0.4,
        },
      },
    }

    -- Accept Copilot suggestion with Enter
    -- vim.keymap.set("i", "<Alt>", function()
    --   local ok, suggestion = pcall(require, "copilot.suggestion")
    --   if ok and suggestion.is_visible() then
    --     suggestion.accept()
    --   else
    --     -- If no Copilot suggestion, insert newline normally
    --     return vim.api.nvim_replace_termcodes("<CR>", true, false, true)
    --   end
    -- end, { silent = true, expr = true, desc = "Accept Copilot suggestion or newline" })
    --
    -- Indent/de-indent in visual mode

    vim.keymap.set("i", "<Tab>", function()
      local ok, suggestion = pcall(require, "copilot.suggestion")
      if ok and suggestion.is_visible() then
        suggestion.accept()
        return ""
      else
        return vim.api.nvim_replace_termcodes("<Tab>", true, false, true)
      end
    end, { silent = true, expr = true, desc = "Copilot or Tab" })
  end,
}
