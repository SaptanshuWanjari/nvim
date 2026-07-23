local function open_nvumi_cursor_ui()
  vim.cmd "Nvumi"

  vim.defer_fn(function()
    local win = vim.api.nvim_get_current_win()
    if not vim.api.nvim_win_is_valid(win) then return end

    local width = math.max(50, math.floor(vim.o.columns * 0.4))
    local height = math.max(8, math.floor(vim.o.lines * 0.3))
    local row = math.floor((vim.o.lines - height) * 0.2)
    local col = math.floor((vim.o.columns - width) * 0.5)

    pcall(vim.api.nvim_win_set_config, win, {
      relative = "editor",
      row = math.max(0, row),
      col = math.max(0, col),
      width = width,
      height = height,
      style = "minimal",
      border = "rounded",
      zindex = 60,
    })
  end, 20)
end

return {
  "josephburgess/nvumi",
  dependencies = {
    "folke/snacks.nvim",
    "nvim-telescope/telescope.nvim",
  },
  cmd = { "Nvumi", "NvumiEvalLine", "NvumiEvalBuf", "NvumiClear" },
  keys = {
    { "<leader>on", open_nvumi_cursor_ui, desc = "Nvumi (cursor UI)" },
  },
  opts = {
    virtual_text = "inline",
    prefix = "  ",
    date_format = "iso",
    width = 0.4,
    height = 0.3,
    keys = {
      run = "<CR>",
      reset = "R",
      yank = "<leader>y",
      yank_all = "<leader>Y",
    },
    custom_conversions = {
      {
        id = "rs",
        phrases = "rs, rupee, rupees, inr",
        base_unit = "money_inr_usd",
        format = "INR",
        ratio = 1,
      },
      {
        id = "usd",
        phrases = "usd, dollar, dollars, us dollar, us dollars",
        base_unit = "money_inr_usd",
        format = "USD",
        ratio = 83,
      },
    },
    custom_functions = {
      {
        def = { id = "hex", phrases = "hex, tohex" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "hex(x) requires a numeric argument" } end
          return { result = string.format("0x%X", x) }
        end,
      },
      {
        def = { id = "bin", phrases = "bin, tobin" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "bin(x) requires a numeric argument" } end
          return { result = "0b" .. vim.fn.printf("%b", x) }
        end,
      },
      {
        def = { id = "minutes", phrases = "minutes, mins" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "minutes(x) requires a numeric argument" } end
          return { result = x * 60 }
        end,
      },
      {
        def = { id = "hours", phrases = "hours, hrs" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "hours(x) requires a numeric argument" } end
          return { result = x * 3600 }
        end,
      },
      {
        def = { id = "kb", phrases = "kb, kib" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "kb(x) requires a numeric argument" } end
          return { result = x * 1024 }
        end,
      },
      {
        def = { id = "mb", phrases = "mb, mib" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "mb(x) requires a numeric argument" } end
          return { result = x * 1024 * 1024 }
        end,
      },
      {
        def = { id = "gb", phrases = "gb, gib" },
        fn = function(args)
          local x = args and args[1]
          if type(x) ~= "number" then return { error = "gb(x) requires a numeric argument" } end
          return { result = x * 1024 * 1024 * 1024 }
        end,
      },
      {
        def = { id = "percent", phrases = "percent, pct" },
        fn = function(args)
          local x = args and args[1]
          local y = args and args[2]
          if type(x) ~= "number" or type(y) ~= "number" then
            return { error = "percent(x, y) requires two numeric arguments" }
          end
          if y == 0 then return { error = "percent(x, y) cannot divide by zero" } end
          return { result = (x / y) * 100 }
        end,
      },
      {
        def = { id = "clamp", phrases = "clamp" },
        fn = function(args)
          local x = args and args[1]
          local min_v = args and args[2]
          local max_v = args and args[3]
          if type(x) ~= "number" or type(min_v) ~= "number" or type(max_v) ~= "number" then
            return { error = "clamp(x, min, max) requires three numeric arguments" }
          end
          return { result = math.max(min_v, math.min(max_v, x)) }
        end,
      },
    },
  },
  config = function(_, opts)
    if vim.fn.executable "numi-cli" == 0 then
      vim.schedule(function()
        vim.notify("nvumi: numi-cli not found in PATH", vim.log.levels.WARN)
      end)
    end
    require("nvumi").setup(opts)
  end,
}
