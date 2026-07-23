return {
  -- blink.cmp with custom source
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      -- Register the custom source
      local previous_enabled = opts.enabled
      opts.enabled = function()
        if vim.b._surround_prompt == true then return true end
        if type(previous_enabled) == "function" then return previous_enabled() end
        return previous_enabled ~= false
      end

      opts.sources = opts.sources or {}
      opts.sources.default = opts.sources.default or { "lsp", "path", "snippets", "buffer" }
      if not vim.tbl_contains(opts.sources.default, "surround") then table.insert(opts.sources.default, "surround") end
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.surround = {
        name = "Surround",
        module = "blink_sources.surround",
      }

      return opts
    end,
  },
}
