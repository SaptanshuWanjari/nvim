return {
  "okuuva/auto-save.nvim",
  cmd = "ASToggle",
  event = { "InsertLeave", "BufLeave", "FocusLost" },
  opts = {
    enabled = true,
    trigger_events = {
      immediate_save = { "BufLeave", "FocusLost", "QuitPre", "VimSuspend" },
      defer_save = { "InsertLeave", "TextChanged" },
      cancel_deferred_save = { "InsertEnter" },
    },
    condition = function(buf)
      local filetype = vim.api.nvim_get_option_value("filetype", { buf = buf })
      local buftype = vim.api.nvim_get_option_value("buftype", { buf = buf })
      local modifiable = vim.api.nvim_get_option_value("modifiable", { buf = buf })
      local readonly = vim.api.nvim_get_option_value("readonly", { buf = buf })

      if buftype ~= "" or not modifiable or readonly then return false end

      local web_filetypes = {
        ["javascript"] = true,
        ["typescript"] = true,
        ["jsx"] = true,
        ["tsx"] = true,
        ["javascriptreact"] = true,
        ["typescriptreact"] = true,
        ["css"] = true,
        ["html"] = true,
        ["json"] = true,
        ["yaml"] = true,
        ["toml"] = true,
        ["markdown"] = true,
        ["tex"] = true,
      }

      return web_filetypes[filetype] == true
    end,
    write_all_buffers = false,
    debounce_delay = 1200,
  },
}
