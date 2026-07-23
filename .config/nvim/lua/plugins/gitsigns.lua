return {
  {
    "lewis6991/gitsigns.nvim",
    opts = function(_, opts)
      opts = opts or {}

      opts.signs = {
        add = { text = "┃" },
        change = { text = "┃" },
        delete = { text = "▁" },
        topdelete = { text = "▔" },
        changedelete = { text = "┇" },
        untracked = { text = "┆" },
      }

      opts.signs_staged = {
        add = { text = "┃" },
        change = { text = "┃" },
        delete = { text = "▁" },
        topdelete = { text = "▔" },
        changedelete = { text = "┇" },
        untracked = { text = "┆" },
      }

      opts.signs_staged_enable = true
      opts.attach_to_untracked = true
      opts.update_debounce = 50
      opts.watch_gitdir = vim.tbl_deep_extend("force", opts.watch_gitdir or {}, {
        follow_files = true,
      })

      return opts
    end,
    init = function()
      local group = vim.api.nvim_create_augroup("CodeCompanionGitSignsRefresh", {
        clear = true,
      })

      local function refresh_git_signs()
        local ok, gitsigns = pcall(require, "gitsigns")
        if ok then vim.schedule(gitsigns.refresh) end
      end

      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = {
          "CodeCompanionInlineFinished",
          "CodeCompanionToolsFinished",
        },
        callback = refresh_git_signs,
      })
    end,
  },
}
