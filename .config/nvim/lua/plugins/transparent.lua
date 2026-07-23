return {
  {
    "xiyaowong/transparent.nvim",
    opts = {
      on_clear = function()
        local function clear_bg(group)
          local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
          if not ok or not hl then return end
          hl.bg = nil
          hl.ctermbg = nil
          vim.api.nvim_set_hl(0, group, hl)
        end

        -- Remove visible seams between tabline/content/statusline when transparent.
        local groups = {
          "TabLine",
          "TabLineFill",
          "TabLineSel",
          "StatusLine",
          "StatusLineNC",
          "WinSeparator",
          "VertSplit",
          "BufferLineFill",
          "BufferLineOffsetSeparator",
          "BufferLineSeparator",
          "BufferLineSeparatorVisible",
          "BufferLineSeparatorSelected",
          "BufferLineTabSeparator",
          "BufferLineTabSeparatorSelected",
        }

        for _, group in ipairs(groups) do
          clear_bg(group)
        end
      end,
    },
    config = function(_, opts)
      local transparent = require "transparent"
      transparent.setup(opts)

      local function socket_exists(listen_on)
        local path = listen_on and listen_on:match "^unix:(.+)$"
        return path and vim.uv.fs_stat(path) ~= nil
      end

      local function tmux_environment(name)
        if not vim.env.TMUX then return nil end
        local output = vim.fn.system { "tmux", "show-environment", "-g", name }
        if vim.v.shell_error ~= 0 then return nil end
        return output:match(name .. "=(%S+)")
      end

      local function kitty_listen_on()
        local candidates = {
          vim.env.KITTY_LISTEN_ON,
          tmux_environment "KITTY_LISTEN_ON",
          "unix:/tmp/kitty",
        }

        for _, candidate in ipairs(candidates) do
          if candidate and candidate ~= "" and socket_exists(candidate) then return candidate end
        end
      end

      local function set_kitty_blur(blur)
        local listen_on = kitty_listen_on()
        if not listen_on then return end

        local cmd = {
          "kitty",
          "@",
          "--to",
          listen_on,
          "load-config",
          "--override",
          "background_blur=" .. blur,
        }

        pcall(vim.fn.jobstart, cmd, { detach = true })
      end

      local blur_group = vim.api.nvim_create_augroup("KittyBlurWhileNvim", { clear = true })
      vim.api.nvim_create_autocmd("VimEnter", {
        group = blur_group,
        callback = function() set_kitty_blur "32" end,
      })
      vim.api.nvim_create_autocmd("VimLeavePre", {
        group = blur_group,
        callback = function() set_kitty_blur "0" end,
      })

      -- Keep these UI surfaces transparent.
      transparent.clear_prefix "BufferLine"
      transparent.clear_prefix "NeoTree"
      transparent.clear_prefix "TabLine"

      -- Intentionally do NOT clear lualine highlights.
      -- This keeps statusline labels following the active colorscheme.
      vim.schedule(function() set_kitty_blur "32" end)
    end,
  },
}
