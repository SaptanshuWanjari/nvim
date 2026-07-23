---@type LazySpec
return {
  {
    "wakatime/vim-wakatime",
    init = function()
      -- Pin the CLI path to disable auto-update install chatter on startup.
      local home = vim.env.WAKATIME_HOME or vim.env.HOME or "~"
      vim.g.wakatime_CLIPath = home .. "/.wakatime/wakatime-cli"
    end,
    config = function()
      local notify = vim.notify
      vim.notify = function(msg, level, opts)
        if type(msg) == "string" and msg:match "^%[WakaTime%] .* disabled%.$" then return end
        notify(msg, level, opts)
      end

      pcall(function()
        pcall(vim.cmd, "silent! WakaTimeDebugDisable")
        pcall(vim.cmd, "silent! WakaTimeStatusBarDisable")
      end)
      vim.notify = notify
    end,
  },
}
