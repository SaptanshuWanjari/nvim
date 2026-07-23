---@type LazySpec
return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.sections = opts.sections or {}
      -- Keep only filetype on the right: removes encoding + fileformat (OS style segment).
      opts.sections.lualine_x = { "filetype" }
    end,
  },
}
