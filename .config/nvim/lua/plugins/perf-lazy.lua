---@type LazySpec
return {
  {
    "OXY2DEV/markview.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.preview = opts.preview or {}
      opts.preview.condition = function(bufnr)
        if not require("core.perf").markdown_preview_allowed(bufnr) then return false end
        return nil
      end
      opts.preview.max_buf_lines = 2500
      return opts
    end,
  },
  {
    "ThePrimeagen/harpoon",
    lazy = true,
  },
}
