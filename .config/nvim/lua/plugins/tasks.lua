return {
  "SaptanshuWanjari/tasks.nvim",
  cmd = { "Tasks", "TaskAdd", "TaskRun" },
  keys = {
    {
      "<leader>tt",
      function() vim.cmd "Tasks" end,
      mode = "n",
      silent = true,
      desc = "Run Tasks",
    },
  },
  opts = {
    keymap = {
      enabled = true,
      lhs = "<leader>tt",
      mode = "n",
      desc = "Run Tasks",
    },
  },

  -- Optional overrides (plugin has sane defaults in its own lazy.lua):
  -- opts = {
  --   keymap = {
  --     enabled = true,       -- set false to disable mapping
  --     lhs = "<leader>tt",   -- custom key
  --     mode = "n",           -- map mode
  --     desc = "Run Tasks",   -- description
  --   },
  -- },

  -- Optional explicit lazy triggers (plugin already defines these):
  -- cmd = { "Tasks", "TaskAdd", "TaskRun" },
  -- keys = {
  --   { "<leader>tt", desc = "Run Tasks" },
  -- },
}
