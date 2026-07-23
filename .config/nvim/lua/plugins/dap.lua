return {
  -- Core DAP
  {
    "mfussenegger/nvim-dap",
    cmd = {
      "DapContinue",
      "DapLoadLaunchJSON",
      "DapNew",
      "DapRestartFrame",
      "DapSetLogLevel",
      "DapShowLog",
      "DapStepInto",
      "DapStepOut",
      "DapStepOver",
      "DapTerminate",
      "DapToggleBreakpoint",
    },
    config = function()
      local dap = require "dap"
      local js_debug_adapter = vim.fn.stdpath "data" .. "/mason/bin/js-debug-adapter"

      if vim.fn.executable(js_debug_adapter) == 1 then
        for _, adapter in ipairs { "pwa-node", "pwa-chrome", "pwa-msedge", "node-terminal", "pwa-extensionHost" } do
          dap.adapters[adapter] = {
            type = "server",
            host = "127.0.0.1",
            port = "${port}",
            executable = {
              command = js_debug_adapter,
              args = { "${port}" },
            },
          }
        end

        local js_configurations = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch current file",
            program = "${file}",
            cwd = "${workspaceFolder}",
            console = "integratedTerminal",
            sourceMaps = true,
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
            sourceMaps = true,
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to 127.0.0.1:9229",
            address = "127.0.0.1",
            port = 9229,
            cwd = "${workspaceFolder}",
            sourceMaps = true,
          },
        }

        for _, filetype in ipairs { "javascript", "typescript", "javascriptreact", "typescriptreact" } do
          dap.configurations[filetype] = dap.configurations[filetype] or js_configurations
        end
      end
    end,
  },

  -- UI for DAP
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio", -- required now
    },
    config = function()
      local dap = require "dap"
      local dapui = require "dapui"

      dapui.setup()

      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
    end,
  },

  -- lazydev for type support (THIS is what README hints at)
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        "nvim-dap-ui",
      },
    },
  },
}
