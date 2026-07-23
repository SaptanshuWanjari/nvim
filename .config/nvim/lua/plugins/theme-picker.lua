return {
  {
    "nvim-telescope/telescope.nvim",
    opts = function(_, opts)
      local actions = require "telescope.actions"
      local action_state = require "telescope.actions.state"

      opts.pickers = opts.pickers or {}

      opts.pickers.colorscheme = {
        enable_preview = true,

        attach_mappings = function(prompt_bufnr, map)
          local function apply_theme()
            local selection = action_state.get_selected_entry()
            if selection then vim.cmd("colorscheme " .. selection[1]) end
          end

          -- 🔥 LIVE PREVIEW (THIS is what you were missing)
          map("i", "<C-n>", function()
            actions.move_selection_next(prompt_bufnr)
            apply_theme()
          end)

          map("i", "<C-p>", function()
            actions.move_selection_previous(prompt_bufnr)
            apply_theme()
          end)

          -- Apply on enter (final confirm)
          map("i", "<CR>", function()
            apply_theme()
            actions.close(prompt_bufnr)
          end)

          return true
        end,
      }
    end,
  },
}
