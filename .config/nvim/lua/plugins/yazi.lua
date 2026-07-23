return {
  {
    "mikavilpas/yazi.nvim",
    event = "VeryLazy",
    dependencies = {
      "folke/snacks.nvim",
    },
    keys = {
      -- Open Yazi at the current file's directory
      {
        "<leader>fy",
        function()
          -- Passes nil for the state, and the current buffer's directory
          require("yazi").yazi(nil, vim.fn.expand "%:p:h")
        end,
        desc = "Open Yazi (current file dir)",
      },
      -- Open Yazi, starting from the project root
      {
        "<leader>fY",
        function() require("yazi").yazi(nil, vim.fn.getcwd()) end,
        desc = "Open Yazi (project root)",
      },
    },

    ---@type YaziConfig
    opts = {
      open_for_directories = false,
      open_multiple_tabs = false,
      open_file_function = function(chosen_file, config, state)
        if chosen_file and vim.fn.isdirectory(chosen_file) == 1 then
          vim.api.nvim_set_current_dir(chosen_file)
          return
        end
        vim.cmd("edit " .. vim.fn.fnameescape(chosen_file))
      end,
      floating_window_scaling_factor = 0.85,
      yazi_floating_window_winblend = 0,
      yazi_floating_window_border = "rounded",
      log_level = vim.log.levels.OFF,
      hooks = {
        yazi_opened = function(preselected_path, buffer, config) end,
        yazi_closed_successfully = function(chosen_file, config, state) end,
        yazi_opened_multiple_files = function(chosen_files, config, state)
          if chosen_files and #chosen_files > 1 then
            local qf_list = {}
            for _, file in ipairs(chosen_files) do
              table.insert(qf_list, { filename = file, lnum = 1, col = 1 })
            end
            vim.fn.setqflist(qf_list, "r")
            vim.cmd "copen"
          end
        end,
      },
      integrations = {
        hdrop = false,
        grep_in_directory = function(directory) require("snacks").picker.grep { cwd = directory } end,
        netrw = "disabled",
      },
    },
  },
}
