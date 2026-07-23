return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = function(_, opts)
      opts = opts or {}

      -- Add visible borders to Neo-tree dialogs like add/rename/delete prompts.
      opts.popup_border_style = "rounded"
      opts.use_popups_for_input = true

      opts.window = opts.window or {}
      opts.window.popup = opts.window.popup or {}
      opts.window.popup.border = "rounded"

      local function set_source_popup_border(source)
        opts[source] = opts[source] or {}
        opts[source].window = opts[source].window or {}
        opts[source].window.popup = opts[source].window.popup or {}
        opts[source].window.popup.border = "rounded"
      end

      set_source_popup_border "filesystem"
      set_source_popup_border "buffers"
      set_source_popup_border "git_status"
      set_source_popup_border "document_symbols"
    end,
  },
}
