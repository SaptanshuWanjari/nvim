---@type LazySpec
return {
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    enabled = true,
    lazy = true,
    opts = function(_, opts)
      opts = opts or {}
      opts.enable_autocmd = false
      opts.custom_calculation = function(node)
        while node do
          local t = node:type()
          if
            t == "jsx_element"
            or t == "jsx_fragment"
            or t == "jsx_self_closing_element"
            or t == "jsx_opening_element"
            or t == "jsx_closing_element"
            or t == "jsx_text"
            or t == "jsx_expression"
          then
            return "{/* %s */}"
          end
          node = node:parent()
        end
      end
      return opts
    end,
    init = function()
      local get_option = vim.filetype.get_option
      vim.filetype.get_option = function(filetype, option)
        if option ~= "commentstring" then return get_option(filetype, option) end

        local ok, internal = pcall(require, "ts_context_commentstring.internal")
        if ok then
          local cs = internal.calculate_commentstring()
          if cs and cs ~= "" then return cs end
        end

        return get_option(filetype, option)
      end
    end,
  },
}
