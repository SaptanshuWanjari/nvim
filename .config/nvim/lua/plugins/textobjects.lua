---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter-textobjects",
  opts = function(_, opts)
    if not opts.select then opts.select = {} end
    opts.select.enable = true
    opts.select.keymaps = {
      ["ae"] = { query = "@element.outer", desc = "around JSX element" },
      ["ie"] = { query = "@element.inner", desc = "inside JSX element" },
      ["af"] = { query = "@fragment.outer", desc = "around JSX fragment" },
      ["if"] = { query = "@fragment.inner", desc = "inside JSX fragment" },
      ["ax"] = { query = "@expression.outer", desc = "around JSX expression" },
      ["ix"] = { query = "@expression.inner", desc = "inside JSX expression" },
    }
    return opts
  end,
}
