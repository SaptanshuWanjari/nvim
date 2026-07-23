return {
  {
    "Saghen/blink.cmp",
    opts = function(_, opts)
      -- JSX auto-close tag logic on completion accept
      local function accept_with_jsx_tag_close(cmp)
        local accepted = cmp.accept()
        if not accepted then return end
        local ft = vim.bo.filetype
        local jsx_like = ft == "javascriptreact" or ft == "typescriptreact" or ft == "jsx" or ft == "tsx"
        if not jsx_like then return true end
        vim.schedule(function()
          local row, col = unpack(vim.api.nvim_win_get_cursor(0))
          local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
          local before = line:sub(1, col)
          local after = line:sub(col + 1)
          if before:match "<[%u][%w%._:-]*$" and not after:match "^%s*/?>" then
            local key = vim.api.nvim_replace_termcodes(" />", true, false, true)
            vim.api.nvim_feedkeys(key, "in", false)
            return
          end
          if before:match "<[%a_][%w%._:-]*$" and not after:match "^%s*/?>" then
            local key = vim.api.nvim_replace_termcodes(">", true, false, true)
            vim.api.nvim_feedkeys(key, "in", false)
          end
        end)
        return true
      end

      opts = opts or {}
      local previous_enabled = opts.enabled
      opts.enabled = function()
        if vim.b._surround_prompt == true then return true end
        if type(previous_enabled) == "function" then return previous_enabled() end
        return previous_enabled ~= false
      end

      -- Sources: add surround source, enabled only in the surround prompt buffer.
      opts.sources = opts.sources or {}
      opts.sources.default = opts.sources.default or { "lsp", "path", "snippets", "buffer" }
      if not vim.tbl_contains(opts.sources.default, "surround") then table.insert(opts.sources.default, "surround") end
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.surround = {
        name = "Surround",
        module = "blink_sources.surround",
      }

      -- Keymaps
      opts.keymap = opts.keymap or {}
      opts.keymap["<Tab>"] = { "fallback" }
      opts.keymap["<S-Tab>"] = { "fallback" }
      opts.keymap["<C-n>"] = { "select_next", "fallback" }
      opts.keymap["<C-p>"] = { "select_prev", "fallback" }
      opts.keymap["<C-j>"] = { accept_with_jsx_tag_close, "fallback" }
      opts.keymap["<C-CR>"] = { accept_with_jsx_tag_close, "fallback" }
      opts.keymap["<C-Enter>"] = { accept_with_jsx_tag_close, "fallback" }
      opts.keymap["<C-e>"] = false

      return opts
    end,
  },
}
