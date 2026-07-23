---@type LazySpec
return {
  {
    "3rd/image.nvim",
    lazy = true,
    opts = {},
    config = function(_, opts)
      require("image").setup(opts)

      vim.api.nvim_clear_autocmds({
        group = "image.nvim",
        event = { "WinResized", "WinNew" },
      })

      vim.api.nvim_create_autocmd({ "WinResized", "WinNew" }, {
        group = "image.nvim",
        callback = function()
          local ok, image = pcall(require, "image")
          if not ok or not image.is_enabled() then return end

          for _, current_image in ipairs(image.get_images()) do
            if current_image.window then
              local win_ok, win_valid = pcall(vim.api.nvim_win_is_valid, current_image.window)
              if not win_ok or not win_valid then
                pcall(function() current_image:clear(true) end)
              else
                local buf_valid = true
                if current_image.buffer then
                  local buf_ok
                  buf_ok, buf_valid = pcall(vim.api.nvim_buf_is_valid, current_image.buffer)
                  if not buf_ok then buf_valid = false end
                end

                if not buf_valid then
                  pcall(function() current_image:clear(true) end)
                else
                  pcall(function()
                    current_image:clear()
                    current_image:render()
                  end)
                end
              end
            end
          end
        end,
      })
    end,
  },
  {
    "kawre/leetcode.nvim",
    cmd = "Leet",
    dependencies = {
      { "3rd/image.nvim" },
    },
    opts = {
      image_support = true,
      hooks = {
        ["question_enter"] = {
          function(question)
            vim.schedule(function()
              local desc = question.description
              if desc and desc.winid and vim.api.nvim_win_is_valid(desc.winid) then
                vim.api.nvim_set_option_value("wrap", true, { win = desc.winid })
                vim.api.nvim_set_option_value("linebreak", true, { win = desc.winid })
                vim.api.nvim_set_option_value("breakindent", true, { win = desc.winid })

                if type(desc.draw) == "function" then desc:draw() end
              end
            end)
          end,
        },
      },
    },
    keys = {
      -- Menu / navigation
      { "<leader>Lm", "<cmd>Leet<CR>", desc = "LeetCode Menu" },
      { "<leader>Ll", "<cmd>Leet list<CR>", desc = "Problem List" },
      { "<leader>Ld", "<cmd>Leet daily<CR>", desc = "Daily Question" },
      { "<leader>Lr", "<cmd>Leet random<CR>", desc = "Random Question" },
      { "<leader>LT", "<cmd>Leet tabs<CR>", desc = "Question Tabs" },
      { "<leader>Lx", "<cmd>Leet exit<CR>", desc = "Exit LeetCode" },

      -- Current question actions
      { "<leader>Lt", "<cmd>Leet run<CR>", desc = "Run / Test" },
      { "<leader>Ls", "<cmd>Leet submit<CR>", desc = "Submit Solution" },
      { "<leader>Lc", "<cmd>Leet console<CR>", desc = "Toggle Console" },
      { "<leader>Li", "<cmd>Leet info<CR>", desc = "Question Info" },
      { "<leader>Lo", "<cmd>Leet open<CR>", desc = "Open in Browser" },
      { "<leader>Ly", "<cmd>Leet yank<CR>", desc = "Yank Code" },
      { "<leader>LL", "<cmd>Leet lang<CR>", desc = "Change Language" },
      { "<leader>LR", "<cmd>Leet reset<CR>", desc = "Reset Code" },
      { "<leader>LS", "<cmd>Leet last_submit<CR>", desc = "Restore Last Submit" },
      { "<leader>Lp", "<cmd>Leet desc toggle<CR>", desc = "Toggle Description" },
      { "<leader>Lk", "<cmd>Leet desc stats<CR>", desc = "Toggle Stats" },
      { "<leader>Le", "<cmd>Leet restore<CR>", desc = "Restore Layout" },

      -- Maintenance
      { "<leader>Lu", "<cmd>Leet cache update<CR>", desc = "Update Cache" },
    },
  },
}
