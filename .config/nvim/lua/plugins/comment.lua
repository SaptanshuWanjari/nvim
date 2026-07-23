---@type LazySpec
return {
  {
    "numToStr/Comment.nvim",
    enabled = true,
    keys = {
      {
        "<leader>/",
        function() require("Comment.api").toggle.blockwise.current() end,
        mode = "n",
        desc = "Comment block (current line)",
      },
      {
        "<leader>/",
        function() require("Comment.api").toggle.blockwise(vim.fn.visualmode()) end,
        mode = "x",
        desc = "Comment block (selection)",
      },
    },
    opts = function(_, opts)
      opts = opts or {}
      local ok, integration = pcall(require, "ts_context_commentstring.integrations.comment_nvim")
      if ok then opts.pre_hook = integration.create_pre_hook() end
      return opts
    end,
  },
}
