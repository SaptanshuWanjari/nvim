local function get_telescope_extension(name)
  local ok_telescope, telescope = pcall(require, "telescope")
  if not ok_telescope then
    vim.notify("Telescope is not available", vim.log.levels.ERROR)
    return nil
  end

  local ok_load = pcall(telescope.load_extension, name)
  if not ok_load then
    vim.notify(string.format("Telescope extension '%s' is not installed", name), vim.log.levels.WARN)
    return nil
  end

  return telescope.extensions[name]
end

local function run_telescope_extension(name, callback)
  return function()
    local extension = get_telescope_extension(name)
    if extension then callback(extension) end
  end
end

local function ensure_preview_split_layout()
  local ok_layout, layout_strategies = pcall(require, "telescope.pickers.layout_strategies")
  if not ok_layout or layout_strategies.preview_split then return end

  local resolve = require "telescope.config.resolve"
  local p_window = require "telescope.pickers.window"

  layout_strategies.preview_split = function(self, max_columns, max_lines, layout_config)
    layout_config = layout_config or {}
    if not self.previewer then return layout_strategies.horizontal(self, max_columns, max_lines, layout_config) end

    local initial_options = p_window.get_initial_window_options(self)
    local preview = initial_options.preview
    local results = initial_options.results
    local prompt = initial_options.prompt

    local width = resolve.resolve_width(layout_config.width or 0.95)(self, max_columns, max_lines)
    local height = resolve.resolve_height(layout_config.height or 0.9)(self, max_columns, max_lines)
    width = math.min(width, max_columns)
    height = math.min(height, max_lines)

    local bs = (preview.border == true or results.border == true or prompt.border == true) and 1 or 0
    local inner_total_h = math.max(3, height - 4 * bs)
    local inner_total_w = math.max(20, width - 4 * bs)

    local preview_ratio = layout_config.preview_height or 0.8
    local prompt_ratio = layout_config.prompt_width or 0.3

    local preview_h = math.max(1, math.floor(inner_total_h * preview_ratio))
    local bottom_h = math.max(1, inner_total_h - preview_h)

    local prompt_w = math.max(10, math.floor(inner_total_w * prompt_ratio))
    local results_w = math.max(10, inner_total_w - prompt_w)
    prompt_w = inner_total_w - results_w

    local left = math.floor((max_columns - width) / 2)
    local top = math.floor((max_lines - height) / 2)

    preview.line = top + bs + 1
    preview.col = left + bs + 1
    preview.height = preview_h
    preview.width = width - 2 * bs

    local bottom_line = preview.line + preview.height + 1 + bs
    prompt.line = bottom_line
    prompt.col = left + bs + 1
    prompt.height = bottom_h
    prompt.width = prompt_w

    results.line = bottom_line
    results.col = prompt.col + prompt.width + 1 + bs
    results.height = bottom_h
    results.width = results_w

    return {
      preview = preview,
      results = results,
      prompt = prompt,
    }
  end
end

local function get_preview_split(opts)
  ensure_preview_split_layout()
  opts = opts or {}

  local base_opts = {
    layout_strategy = "preview_split",
    sorting_strategy = "ascending",
    preview = {
      treesitter = { enable = false },
    },
    layout_config = {
      width = 0.95,
      height = 0.9,
      preview_height = 0.8,
      prompt_width = 0.3,
    },
    results_title = false,
    preview_title = false,
    prompt_title = false,
  }

  return vim.tbl_deep_extend("force", base_opts, opts)
end

local function open_noice_history_ivy()
  local extension = get_telescope_extension "noice"
  if not extension or type(extension.noice) ~= "function" then
    require("noice").cmd "history"
    return
  end

  local ok_themes, themes = pcall(require, "telescope.themes")
  local opts = ok_themes and themes.get_ivy() or {}
  extension.noice(opts)
end

local function I(icon, color) return { icon = icon .. " ", color = color } end

return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts_extend = { "spec" },
    opts = {
      preset = "helix",
      delay = 300,
      notify = false,

      keys = {
        scroll_down = "<c-d>",
        scroll_up = "<c-u>",
      },

      win = {
        border = "none",
        padding = { 1, 2 },
      },

      layout = {
        width = { min = 20 },
        spacing = 5,
        align = "left",
      },

      icons = {
        breadcrumb = "»",
        separator = "󰁔",
        group = "",
        mappings = false,
        rules = false,
        keys = {
          Up = "󰜷",
          Down = "󰜮",
          Left = "󰜱",
          Right = "󰜴",
          C = "󰘴",
          M = "󰘵",
          D = "󰘳",
          S = "󰘶",
          CR = "󰌑",
          Esc = "󱊷",
          ScrollWheelDown = "󱕐",
          ScrollWheelUp = "󱕑",
          NL = "󰌑",
          BS = "󰁮",
          Space = "󱁐",
          Tab = "󰌒",
        },
      },

      spec = {
        {
          mode = { "n", "x", "v" },

          -- ══════════════════════════════════════════════════════
          --  BUFFERS (b)
          -- ══════════════════════════════════════════════════════

          {
            "<leader>b",
            group = "buffers",
            icon = I("󰓩", "blue"),
            { "<leader>bb", desc = "Telescope Buffers", icon = I("󰕹", "blue") },
            { "<leader>bd", desc = "Delete Buffer", icon = I("󰆴", "red") },
            { "<leader>bD", desc = "Force Delete Buffer", icon = I("󰆴", "red") },
            { "<leader>b<", desc = "Move Buffer Left", icon = I("󰬅", "blue") },
            { "<leader>b>", desc = "Move Buffer Right", icon = I("󰬆", "blue") },
            { "<leader>bp", desc = "Pin/Unpin Buffer", icon = I("󰍁", "yellow") },
            { "<leader>bo", desc = "Close All But Pinned", icon = I("󰆴", "red") },
            { "<leader>bO", desc = "Close All But Current", icon = I("󰆴", "red") },
            { "<leader>bc", desc = "Close Buffer", icon = I("󰆴", "red") },
          },

          -- ══════════════════════════════════════════════════════
          --  WINDOWS (w)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>w",
            group = "windows",
            icon = I("󱂬", "cyan"),
            proxy = "<c-w>",
            expand = function() return require("which-key.extras").expand.win() end,
            { "<leader>wv", desc = "Split Vertical", icon = I("󰫎", "cyan") },
            { "<leader>wh", desc = "Split Horizontal", icon = I("󰫏", "cyan") },
            { "<leader>we", desc = "Equalize Splits", icon = I("󰉒", "cyan") },
            { "<leader>wx", desc = "Close Split", icon = I("󰆴", "red") },
          },

          -- ══════════════════════════════════════════════════════
          --  EXPLORER (e)
          -- ════════════════════════════════════════════
          {
            "<leader>e",
            group = "explorer",
            icon = I("󰙅", "yellow"),
            { "<leader>ee", desc = "Toggle Explorer", icon = I("󰙅", "yellow") },
            {
              "<leader>er",
              function()
                local mf = require "mini.files"
                local path = vim.api.nvim_buf_get_name(0)
                if path ~= "" then
                  mf.open(path, true) -- mf.reveal_cwd() -- optional tweak
                end
              end,
              desc = "Reveal MiniFiles",
            },
            -- { "<leader>ey", desc = "Yazi File Picker", icon = I("󰢞", "yellow") },
            -- { "<leader>ez", desc = "Zoxide Directory List", icon = I("󰢞", "yellow") },
            { "<leader>ed", desc = "Open Yazi", icon = I("󰢞", "yellow") },
          },

          -- ══════════════════════════════════════════════════════
          --  SEARCH (s)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>s",
            group = "search",
            icon = I("󰍉", "blue"),
            -- { "<leader><leader>", desc = "Smart Find Files (CWD)", icon = I("󰍉", "blue") },
            -- { "<leader>sr", desc = "Recent Files", icon = I("󰋚", "blue") },
            { "<leader>sr", desc = "Search and Replace", icon = I("󰋚", "blue") },
            { "<leader>sc", desc = "Find Config Files", icon = I("󰒕", "orange") },
            { "<leader>sw", desc = "Search Word", icon = I("󰊄", "blue") },
            { "<leader>sW", desc = "Search WORD", icon = I("󰊄", "blue") },
            { "<leader>sg", desc = "Live Grep (Args)", icon = I("󰊄", "blue") },
            { "<leader>se", desc = "Search exact word", icon = I("󰊄", "blue") },
            { "<leader>st", desc = "All TODOs", icon = I("󰔎", "cyan") },
            { "<leader>sT", desc = "Main TODOs", icon = I("󰔎", "cyan") },
            { "<leader>sk", desc = "Search Keymaps", icon = I("󰌌", "green") },
            { '<leader>s"', desc = "Registers", icon = I("󰥑", "purple") },
            { "<leader>s/", desc = "Search History", icon = I("󰋚", "blue") },
            { "<leader>sa", desc = "Autocmds", icon = I("󰘦", "orange") },
            { "<leader>sb", desc = "Buffer Lines", icon = I("󰍉", "blue") },
            { "<leader>sC", desc = "Command History", icon = I("󰋚", "blue") },
            { "<leader>sh", desc = "Help Pages", icon = I("󰋖", "cyan") },
            { "<leader>sp", desc = "Commands", icon = I("󰐆", "orange") },
            { "<leader>sy", desc = "Search Yanks/Clipboard", icon = I("󰅇", "yellow") },
            { "<leader>sn", desc = "Notify History", icon = I("󰋖", "cyan") },
            { "<leader>snH", desc = "Notification History", icon = I("󰋚", "blue") },
            { "<leader>sP", desc = "Spectre (project search & replace)", icon = I("󰦛", "red") },
          },

          -- ══════════════════════════════════════════════════════
          --  CODE (c)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>c",
            group = "code",
            icon = I("󰅱", "orange"),
            { "<leader>cc", desc = "Code Actions", icon = I("󰌵", "cyan") },
            { "<leader>cr", desc = "Rename Symbol", icon = I("󰑕", "orange") },
            { "<leader>cf", desc = "Format Buffer", icon = I("󰉢", "green") },
            { "<leader>cd", desc = "Line Diagnostics", icon = I("󰒡", "red") },
            { "<leader>cD", desc = "Workspace Diagnostics", icon = I("󰒡", "red") },
            { "<leader>cs", desc = "Document Symbols", icon = I("󰘦", "blue") },
            { "<leader>cS", desc = "Workspace Symbols", icon = I("󰘦", "blue") },
            { "<leader>cR", desc = "References", icon = I("󰈇", "cyan") },
            { "<leader>cj", desc = "Next Diagnostic", icon = I("󰒭", "yellow") },
            { "<leader>ck", desc = "Prev Diagnostic", icon = I("󰒮", "yellow") },
          },

          -- ══════════════════════════════════════════════════════
          --  Debug (d)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>d",
            group = "debug",
            icon = I("󰒡", "red"),
          },

          -- ══════════════════════════════════════════════════════
          --  FORMAT (f)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>f",
            group = "Find",
            icon = I("󰉼", "green"),
            { "<leader>ft", desc = "Theme Picker", icon = I("󰸌", "purple") },
            { "<leader>fc", desc = "CSV (NuShell)", icon = I("󰈙", "green") },
          },

          -- ══════════════════════════════════════════════════════
          --  Kulala (m)
          -- ══════════════════════════════════════════════════════

          {
            "<leader>m",
            group = "Kulala",
            icon = I("󱗆", "cyan"),
          },

          -- ══════════════════════════════════════════════════════
          --  Plugins (p)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>p",
            group = "plugins",
            icon = I("󰏖", "green"),
          },

          -- ══════════════════════════════════════════════════════
          --  LSP (l)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>l",
            group = "lsp",
            icon = I("󰙅", "cyan"),
            { "<leader>la", desc = "Code Action Preview", icon = I("󰌵", "cyan") },
          },

          -- ══════════════════════════════════════════════════════
          --  TROUBLE (x)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>x",
            group = "trouble",
            icon = I("󱍸", "red"),
          },

          -- ══════════════════════════════════════════════════════
          --  GIT (g)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>g",
            group = "git",
            icon = I("󰊢", "orange"),
          },

          -- ══════════════════════════════════════════════════════
          --  LAZYGIT (lg)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>lg",
            group = "lazygit",
            icon = I("󰊢", "orange"),
            { "<leader>lgg", desc = "LazyGit", icon = I("󰊢", "orange") },
            { "<leader>lgf", desc = "LazyGit Current File", icon = I("󰊢", "orange") },
          },

          -- ══════════════════════════════════════════════════════
          --  GIT SUB-COMMANDS
          -- ══════════════════════════════════════════════════════
          {
            "<leader>ga",
            desc = "Git Add All",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gc",
            desc = "Git Commit",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gp",
            desc = "Git Pull",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gP",
            desc = "Git Push",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gs",
            desc = "Git Status",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gl",
            desc = "Git Log",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gb",
            desc = "Git Branches",
            icon = I("󰊢", "orange"),
          },
          {
            "<leader>gd",
            desc = "Git Diff",
            icon = I("󰊢", "orange"),
          },

          -- ══════════════════════════════════════════════════════
          --  AI (a)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>a",
            group = "AI",
            icon = I("󰭩", "azure"),
            mode = { "n", "v" },
          },

          -- ══════════════════════════════════════════════════════
          --  UI / UNDO / THEME (u)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>u",
            group = "ui/undo",
            icon = I("󰕍", "orange"),
            { "<leader>uu", desc = "Undo History", icon = I("󰕍", "orange") },
            { "<leader>un", desc = "Notify History", icon = I("󰋖", "cyan") },
          },

          -- ══════════════════════════════════════════════════════
          --  SESSION (S)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>S",
            group = "session",
            icon = I("󰆓", "green"),
            mode = { "n", "x", "v" },
          },
          {
            "<leader>Sr",
            desc = "Restore Session",
            icon = I("󰦉", "green"),
          },
          {
            "<leader>Ss",
            desc = "Save Session",
            icon = I("󰆓", "green"),
          },

          -- ══════════════════════════════════════════════════════
          --  TERMINAL (t)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>t",
            group = "terminal",
            icon = I("󰆍", "blue"),
            mode = { "n", "x", "v" },
            { "<leader>tb", desc = "Terminal (Full Buffer)", icon = I("󰆍", "blue") },
            { "<leader>tt", desc = "Tasks", icon = I("󰅪", "blue") },
          },

          -- ══════════════════════════════════════════════════════
          --  TESTS (T)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>T",
            group = "tests",
            icon = I("󰙨", "green"),
            mode = { "n", "x", "v" },
          },

          -- ══════════════════════════════════════════════════════
          --  UI / UX (u)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>u",
            group = "ui/ux",
            icon = I("󰕍", "orange"),
            mode = { "n", "x", "v" },
          },

          -- ══════════════════════════════════════════════════════
          --  WINDOWS (w)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>w",
            group = "windows",
            icon = I("󱂬", "cyan"),
            mode = { "n", "x", "v" },
          },

          -- ══════════════════════════════════════════════════════
          --  LECETCODE (L)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>L",
            group = "leetcode",
            icon = I("󰰍", "green"),
            mode = { "n", "x", "v" },
            { "<leader>Lm", desc = "LeetCode Menu", icon = I("󰆍", "green") },
            { "<leader>Ll", desc = "Problem List", icon = I("󰍉", "blue") },
            { "<leader>Ld", desc = "Daily Question", icon = I("󰃭", "cyan") },
            { "<leader>Lr", desc = "Random Question", icon = I("󰇚", "orange") },
            { "<leader>LT", desc = "Question Tabs", icon = I("󰓩", "blue") },
            { "<leader>Lx", desc = "Exit LeetCode", icon = I("󰗼", "red") },
            { "<leader>Lt", desc = "Run / Test", icon = I("󰑮", "green") },
            { "<leader>Ls", desc = "Submit Solution", icon = I("󰄲", "green") },
            { "<leader>Lc", desc = "Toggle Console", icon = I("󰆍", "cyan") },
            { "<leader>Li", desc = "Question Info", icon = I("󰋼", "blue") },
            { "<leader>Lo", desc = "Open in Browser", icon = I("󰖟", "orange") },
            { "<leader>Ly", desc = "Yank Code", icon = I("󰅌", "yellow") },
            { "<leader>LL", desc = "Change Language", icon = I("󰗊", "purple") },
            { "<leader>LR", desc = "Reset Code", icon = I("󰁯", "red") },
            { "<leader>LS", desc = "Restore Last Submit", icon = I("󰁔", "green") },
            { "<leader>Lp", desc = "Toggle Description", icon = I("󰈙", "cyan") },
            { "<leader>Lk", desc = "Toggle Stats", icon = I("󰄬", "orange") },
            { "<leader>Le", desc = "Restore Layout", icon = I("󰑓", "blue") },
            { "<leader>Lu", desc = "Update Cache", icon = I("󰚰", "yellow") },
          },

          -- ══════════════════════════════════════════════════════
          --  JAVA (J)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>J",
            group = "java",
            icon = I("", "orange"),
            mode = { "n", "x", "v" },
            { "<leader>Jr", desc = "Run (Float)" },
            { "<leader>Jc", desc = "Compile" },
          },

          -- ══════════════════════════════════════════════════════
          --  REFACTOR (r)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>r",
            group = "refactor",
            icon = I("󰑕", "orange"),
            mode = { "n", "x", "v" },
            { "<leader>rn", desc = "Incremental Rename" },
          },

          -- ══════════════════════════════════════════════════════
          --  PYTHON (P)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>P",
            group = "python",
            icon = I("󰌠", "green"),
            mode = { "n", "x", "v" },
            { "<leader>Pr", desc = "Run File" },
            {
              "<leader>Pv",
              group = "virtual env",
              icon = I("󰌠", "green"),
              { "<leader>Pvs", desc = "Select Venv" },
              { "<leader>Pvc", desc = "Select Cached" },
            },
            {
              "<leader>Pt",
              group = "testing",
              icon = I("󰙨", "green"),
              { "<leader>Ptn", desc = "Run Nearest" },
              { "<leader>Ptf", desc = "Run File" },
              { "<leader>Pts", desc = "Toggle Summary" },
              { "<leader>Pto", desc = "Show Output" },
            },
            {
              "<leader>Pd",
              group = "debugging",
              icon = I("󰒡", "red"),
              { "<leader>Pdb", desc = "Toggle Breakpoint" },
              { "<leader>Pdc", desc = "Start/Continue" },
              { "<leader>Pdi", desc = "Step Into" },
              { "<leader>Pdo", desc = "Step Over" },
              { "<leader>Pdt", desc = "Terminate Session" },
              { "<leader>Pdu", desc = "Toggle UI" },
            },
          },

          -- ══════════════════════════════════════════════════════
          --  MARKVIEW (M)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>M",
            group = "markview",
            icon = I("󰍔", "cyan"),
          },

          -- ══════════════════════════════════════════════════════
          --  IRON REPL (i)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>i",
            group = "iron repl",
            icon = I("󰞋", "cyan"),
          },

          -- ══════════════════════════════════════════════════════
          --  HARPOON (h)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>h",
            group = "harpoon",
            icon = I("󱡀", "cyan"),
          },

          -- ══════════════════════════════════════════════════════
          --  HAUNT (H)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>H",
            group = "haunt",
            icon = I("󱙝", "purple"),
            { "<leader>Ha", desc = "Annotate", icon = I("󰆉", "purple") },
            { "<leader>Ht", desc = "Toggle annotation", icon = I("󰆉", "purple") },
            { "<leader>HT", desc = "Toggle all annotations", icon = I("󰆉", "purple") },
            { "<leader>Hd", desc = "Delete bookmark", icon = I("󰆴", "red") },
            { "<leader>HC", desc = "Delete all bookmarks", icon = I("󰆴", "red") },
            { "<leader>Hp", desc = "Previous bookmark", icon = I("󰮸", "blue") },
            { "<leader>Hn", desc = "Next bookmark", icon = I("󰮺", "blue") },
            { "<leader>Hl", desc = "Show Picker", icon = I("󰍉", "blue") },
            { "<leader>Hq", desc = "Send to QF (buffer)", icon = I("󰗐", "cyan") },
            { "<leader>HQ", desc = "Send to QF (all)", icon = I("󰗐", "cyan") },
            { "<leader>Hy", desc = "Yank to Clipboard (buffer)", icon = I("󰅌", "yellow") },
            { "<leader>HY", desc = "Yank to Clipboard (all)", icon = I("󰅌", "yellow") },
          },

          -- ══════════════════════════════════════════════════════
          --  COMMAND PALETTE (cp)
          -- ══════════════════════════════════════════════════════
          {
            "<leader>cp",
            desc = "Command Palette",
            icon = I("󰈇", "orange"),
          },

          -- ══════════════════════════════════════════════════════
          --  DIRECT KEYS (non-leader)
          -- ══════════════════════════════════════════════════════
          { "<S-h>", group = "buffer prev", icon = I("󰮸", "blue") },
          { "<S-l>", group = "buffer next", icon = I("󰮺", "blue") },
          { "[", group = "prev", icon = I("󰒮", "blue") },
          { "]", group = "next", icon = I("󰒭", "blue") },
          { "[B", desc = "Move Buffer Prev", icon = I("󰬅", "blue") },
          { "]B", desc = "Move Buffer Next", icon = I("󰬆", "blue") },
          { "[b", desc = "Prev Buffer", icon = I("󰮸", "blue") },
          { "]b", desc = "Next Buffer", icon = I("󰮺", "blue") },
          { "[t", desc = "Prev TODO Comment", icon = I("󰔎", "cyan") },
          { "]t", desc = "Next TODO Comment", icon = I("󰔎", "cyan") },
          { "<C-a>", desc = "Increment (dial.nvim)", mode = { "n", "v" }, icon = I("󰐕", "green") },
          { "<C-x>", desc = "Decrement (dial.nvim)", mode = { "n", "v" }, icon = I("󰍷", "red") },
          { "g<C-a>", desc = "Increment Sequence (dial.nvim)", mode = { "n", "x" }, icon = I("󰐕", "green") },
          { "g<C-x>", desc = "Decrement Sequence (dial.nvim)", mode = { "n", "x" }, icon = I("󰍷", "red") },
          { "<A-k>", desc = "Move Line/Selection Up (vim-move)", mode = { "n", "v" }, icon = I("󰜷", "blue") },
          { "<A-j>", desc = "Move Line/Selection Down (vim-move)", mode = { "n", "v" }, icon = I("󰜮", "blue") },
          { "<A-h>", desc = "Move Char/Selection Left (vim-move)", mode = { "n", "v" }, icon = I("󰜱", "blue") },
          { "<A-l>", desc = "Move Char/Selection Right (vim-move)", mode = { "n", "v" }, icon = I("󰜴", "blue") },
          { "<C-n>", desc = "Add Next Match Cursor (vim-visual-multi)", mode = { "n", "v" }, icon = I("󱗜", "cyan") },
          { "<C-Up>", desc = "Add Cursor Above (vim-visual-multi)", mode = "n", icon = I("󰜷", "cyan") },
          { "<C-Down>", desc = "Add Cursor Below (vim-visual-multi)", mode = "n", icon = I("󰜮", "cyan") },
          {
            "g",
            group = "goto",
            icon = I("󰑊", "blue"),
            { "gf", desc = "Go to File", icon = I("󰌹", "blue") },
            { "gR", desc = "LSP References", icon = I("󰈇", "cyan") },
            { "gD", desc = "Declaration", icon = I("󰧪", "cyan") },
            { "gd", desc = "Definition", icon = I("󰧪", "cyan") },
            { "gi", desc = "Implementation", icon = I("󰧪", "cyan") },
            { "gt", desc = "Type Definition", icon = I("󰧪", "cyan") },
            { "gx", desc = "Open with System App", icon = I("󰈙", "green") },
          },
          {
            "gs",
            group = "surround",
            icon = I("󰅪", "yellow"),
            { "sa", desc = "Add Surrounding", icon = I("󰅪", "yellow") },
            { "ds", desc = "Delete Surrounding", icon = I("󰅪", "yellow") },
            { "sr", desc = "Replace Surrounding", icon = I("󰅪", "yellow") },
            { "sf", desc = "Find Surrounding →", icon = I("󰅪", "yellow") },
            { "sF", desc = "Find Surrounding ←", icon = I("󰅪", "yellow") },
          },
          { "z", group = "fold", icon = I("󰘖", "yellow") },
        },
      },
    },

    keys = {
      -- ══════════════════════════════════════════════════════
      --  WHICH-KEY TRIGGERS
      -- ══════════════════════════════════════════════════════
      {
        "<leader>?",
        function() require("which-key").show { global = false } end,
        desc = "Buffer Keymaps (which-key)",
      },
      {
        "<C-w><space>",
        function() require("which-key").show { keys = "<c-w>", loop = true } end,
        desc = "Window Hydra Mode",
      },

      -- ══════════════════════════════════════════════════════
      --  DIRECT KEYS (argument handling)
      --  sj/sk (join/split arguments)
      -- ══════════════════════════════════════════════════════
      { "sj", desc = "Join Arguments" },
      { "sk", desc = "Split Arguments" },

      -- Telescope completion (blink.cmp items → telescope)
      { "<A-z>", desc = "Blink Completion Picker", mode = "i" },

      -- Completion
      { "<C-j>", desc = "Accept Completion (blink)", mode = "i" },
      { "<C-CR>", desc = "Accept Completion (blink)", mode = "i" },

      -- ══════════════════════════════════════════════════════
      --  GIT COMMANDS (with actual implementations)
      -- ══════════════════════════════════════════════════════
      {
        "<leader>ga",
        function()
          local result = vim.fn.system "git add ."
          if vim.v.shell_error == 0 then
            vim.notify("Git: All changes staged", vim.log.levels.INFO)
          else
            vim.notify("Git add failed: " .. result, vim.log.levels.ERROR)
          end
        end,
        desc = "Git Add All",
      },
      {
        "<leader>gc",
        function()
          vim.ui.input({ prompt = "Commit message: " }, function(msg)
            if msg and msg ~= "" then
              local result = vim.fn.system("git commit -m " .. vim.fn.shellescape(msg))
              if vim.v.shell_error == 0 then
                vim.notify("Git: Committed successfully", vim.log.levels.INFO)
              else
                vim.notify("Git commit failed: " .. result, vim.log.levels.ERROR)
              end
            end
          end)
        end,
        desc = "Git Commit",
      },
      {
        "<leader>gp",
        function()
          vim.notify("Git: Pulling...", vim.log.levels.INFO)
          local result = vim.fn.system "git pull"
          if vim.v.shell_error == 0 then
            vim.notify("Git: Pull successful", vim.log.levels.INFO)
          else
            vim.notify("Git pull failed: " .. result, vim.log.levels.ERROR)
          end
        end,
        desc = "Git Pull",
      },
      {
        "<leader>gP",
        function()
          vim.notify("Git: Pushing...", vim.log.levels.INFO)
          local result = vim.fn.system "git push"
          if vim.v.shell_error == 0 then
            vim.notify("Git: Push successful", vim.log.levels.INFO)
          else
            vim.notify("Git push failed: " .. result, vim.log.levels.ERROR)
          end
        end,
        desc = "Git Push",
      },

      { "<leader>lgg", "<cmd>LazyGit<CR>", desc = "LazyGit" },
      { "<leader>lgf", "<cmd>LazyGitCurrentFile<CR>", desc = "LazyGit Current File" },
      { "<leader>gs", function() require("telescope.builtin").git_status() end, desc = "Git Status" },
      { "<leader>gl", function() require("telescope.builtin").git_commits() end, desc = "Git Log" },
      { "<leader>gb", function() require("telescope.builtin").git_branches() end, desc = "Git Branches" },
      { "<leader>gd", function() require("telescope.builtin").git_diffs() end, desc = "Git Diff" },

      -- ══════════════════════════════════════════════════════
      --  BUFFERS (implementations)
      -- ══════════════════════════════════════════════════════
      { "<leader>bb", "<cmd>Telescope buffers<CR>", desc = "Telescope Buffers" },
      {
        "<leader>bd",
        function()
          local current = vim.api.nvim_get_current_buf()
          local buffers = vim.api.nvim_list_bufs()
          local visible = {}
          for _, buf in ipairs(buffers) do
            if vim.api.nvim_buf_is_loaded(buf) and vim.fn.buflisted(buf) == 1 then table.insert(visible, buf) end
          end

          if #visible > 1 then vim.cmd "bp" end
          vim.api.nvim_buf_delete(current, { force = false })
        end,
        desc = "Delete Buffer",
      },
      {
        "<leader>bD",
        function()
          local current = vim.api.nvim_get_current_buf()
          local buffers = vim.api.nvim_list_bufs()
          local visible = {}
          for _, buf in ipairs(buffers) do
            if vim.api.nvim_buf_is_loaded(buf) and vim.fn.buflisted(buf) == 1 then table.insert(visible, buf) end
          end

          if #visible > 1 then vim.cmd "bp" end
          vim.api.nvim_buf_delete(current, { force = true })
        end,
        desc = "Force Delete Buffer",
      },
      { "<leader>b<", "<cmd>BufferMovePrevious<CR>", desc = "Move Buffer Left" },
      { "<leader>b>", "<cmd>BufferMoveNext<CR>", desc = "Move Buffer Right" },
      { "<leader>bp", "<cmd>BufferPin<CR>", desc = "Pin/Unpin Buffer" },
      { "<leader>bo", "<cmd>BufferCloseAllButPinned<CR>", desc = "Close All But Pinned" },
      { "<leader>bO", "<cmd>BufferCloseAllButCurrent<CR>", desc = "Close All But Current" },
      { "<leader>bc", "<cmd>BufferClose<CR>", desc = "Close Buffer" },

      -- ══════════════════════════════════════════════════════
      --  WINDOWS (implementations)
      -- ══════════════════════════════════════════════════════
      { "<leader>wv", "<C-w>v", desc = "Split Vertical" },
      { "<leader>wh", "<C-w>s", desc = "Split Horizontal" },
      { "<leader>we", "<C-w>=", desc = "Equalize Splits" },
      { "<leader>wx", "<cmd>close<CR>", desc = "Close Split" },

      -- ══════════════════════════════════════════════════════
      --  EXPLORER (implementations)
      -- ══════════════════════════════════════════════════════
      -- Neo-tree
      { "<leader>ee", "<cmd>Neotree toggle<CR>", desc = "Toggle Explorer" },
      { "<leader>er", "<cmd>Neotree reveal<CR>", desc = "Reveal" },

      -- Other explorers
      -- { "<leader>ey", function() require("yazi").yazi() end, desc = "Yazi File Picker" },
      -- { "<leader>ez", run_telescope_extension("zoxide", function(ext) ext.list() end), desc = "Zoxide Directory List" },
      { "<leader>ed", function() require("yazi").yazi(nil, vim.fn.getcwd()) end, desc = "Open Directory (Yazi)" },

      -- ══════════════════════════════════════════════════════
      --  SEARCH (implementations)
      -- ══════════════════════════════════════════════════════
      {
        "<leader><leader>",
        function() require("telescope.builtin").find_files(require("telescope.themes").get_ivy {}) end,
        desc = "Smart Find Files (CWD)",
      },
      {
        "<leader>ft",
        function() require("telescope.builtin").colorscheme() end,
        desc = "Theme Picker",
      },
      { "<leader>sr", "<cmd>Telescope oldfiles<CR>", desc = "Recent Files" },
      {
        "<leader>sc",
        function()
          require("telescope.builtin").find_files {
            search_dirs = { vim.fn.expand "$HOME/.config/nvchad", vim.fn.expand "$HOME/.config/nvim" },
          }
        end,
        desc = "Find Config Files",
      },
      {
        "<leader>sw",
        function() require("telescope.builtin").grep_string { search = vim.fn.expand "<cword>" } end,
        desc = "Search Word",
      },
      {
        "<leader>sW",
        function() require("telescope.builtin").grep_string { search = vim.fn.expand "<cWORD>" } end,
        desc = "Search WORD",
      },
      {
        "<leader>sg",
        run_telescope_extension("live_grep_args", function(ext)
          ext.live_grep_args(get_preview_split {
            prompt_title = "Search",
            results_title = "Results",
            preview_title = "Preview",
            dynamic_preview_title = true,
            additional_args = function() return { "--hidden" } end,
          })
        end),
        desc = "Live Grep (Args)",
      },
      {
        "<leader>sh",
        function() require("telescope.builtin").help_tags(get_preview_split()) end,
        desc = "Search Help",
      },
      {
        "<leader>se",
        function()
          vim.ui.input({ prompt = "Search exact word: " }, function(input)
            if input and input ~= "" then
              local has_upper = input:match "[A-Z]" ~= nil
              require("telescope.builtin").grep_string {
                search = input,
                use_regex = false,
                word_match = "-w",
                additional_args = has_upper and { "--case-sensitive" } or { "--ignore-case" },
              }
            end
          end)
        end,
        desc = "Search exact word",
      },
      { "<leader>st", "<cmd>Telescope todo-comments<CR>", desc = "All TODOs" },

      -- Search extended
      { "<leader>sk", "<cmd>Telescope keymaps<CR>", desc = "Search Keymaps" },
      { '<leader>s"', "<cmd>Telescope registers<CR>", desc = "Registers" },
      { "<leader>s/", "<cmd>Telescope search_history<CR>", desc = "Search History" },
      { "<leader>sa", "<cmd>Telescope autocommands<CR>", desc = "Autocmds" },
      { "<leader>sb", "<cmd>Telescope current_buffer_fuzzy_find<CR>", desc = "Buffer Lines" },
      { "<leader>sC", "<cmd>Telescope command_history<CR>", desc = "Command History" },
      { "<leader>sh", "<cmd>Telescope help_tags<CR>", desc = "Help Pages" },
      { "<leader>sp", "<cmd>Telescope commands<CR>", desc = "Commands" },
      { "<leader>sy", "<cmd>Telescope neoclip<CR>", desc = "Search Yanks/Clipboard" },
      { "<leader>snH", open_noice_history_ivy, desc = "Notification History" },

      -- Spectre (search & replace)
      { "<leader>sP", function() require("spectre").open() end, desc = "Spectre (project search & replace)" },

      -- ══════════════════════════════════════════════════════
      --  CODE (implementations)
      -- ══════════════════════════════════════════════════════
      { "<leader>cc", function() vim.lsp.buf.code_action() end, desc = "Code Actions", mode = { "n", "v" } },
      { "<leader>cr", function() vim.lsp.buf.rename() end, desc = "Rename Symbol" },
      { "<leader>cf", function() vim.lsp.buf.format { async = true } end, desc = "Format Buffer" },
      { "<leader>cd", function() vim.diagnostic.open_float() end, desc = "Line Diagnostics" },
      { "<leader>cj", function() vim.diagnostic.goto_next() end, desc = "Next Diagnostic" },
      { "<leader>ck", function() vim.diagnostic.goto_prev() end, desc = "Prev Diagnostic" },
      {
        "<leader>cD",
        function() require("telescope.builtin").diagnostics { bufnr = nil } end,
        desc = "Workspace Diagnostics",
      },
      {
        "<leader>cs",
        function() require("telescope.builtin").lsp_document_symbols() end,
        desc = "Document Symbols",
      },
      {
        "<leader>cS",
        function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end,
        desc = "Workspace Symbols",
      },
      {
        "<leader>cR",
        function() require("telescope.builtin").lsp_references() end,
        desc = "References",
      },

      -- ══════════════════════════════════════════════════════
      --  COMMAND PALETTE & SESSION
      -- ══════════════════════════════════════════════════════
      {
        "<leader>cp",
        run_telescope_extension("command_palette", function(ext) ext.palette() end),
        desc = "Command Palette",
      },
      {
        "<leader>tb",
        function()
          vim.cmd "terminal"
          vim.cmd "startinsert"
        end,
        desc = "Terminal (Full Buffer)",
      },
      -- ══════════════════════════════════════════════════════
      --  DIRECT KEYS (non-leader with implementations)
      -- ══════════════════════════════════════════════════════
      { "<S-h>", "<cmd>bprevious<CR>", desc = "Prev Buffer" },
      { "<S-l>", "<cmd>bnext<CR>", desc = "Next Buffer" },
      { "[B", "<cmd>BufferMovePrevious<CR>", desc = "Move Buffer Prev" },
      { "]B", "<cmd>BufferMoveNext<CR>", desc = "Move Buffer Next" },
      { "[b", "<cmd>bprevious<CR>", desc = "Prev Buffer" },
      { "]b", "<cmd>bnext<CR>", desc = "Next Buffer" },
      { "[t", "<cmd>todo-comments.previous<CR>", desc = "Prev TODO Comment" },
      { "]t", "<cmd>todo-comments.next<CR>", desc = "Next TODO Comment" },
      { "<C-a>", desc = "Increment (dial.nvim)", mode = { "n", "v" } },
      { "<C-x>", desc = "Decrement (dial.nvim)", mode = { "n", "v" } },
      { "g<C-a>", desc = "Increment Sequence (dial.nvim)", mode = { "n", "x" } },
      { "g<C-x>", desc = "Decrement Sequence (dial.nvim)", mode = { "n", "x" } },
      { "<A-k>", desc = "Move Line/Selection Up (vim-move)", mode = { "n", "v" } },
      { "<A-j>", desc = "Move Line/Selection Down (vim-move)", mode = { "n", "v" } },
      { "<A-h>", desc = "Move Char/Selection Left (vim-move)", mode = { "n", "v" } },
      { "<A-l>", desc = "Move Char/Selection Right (vim-move)", mode = { "n", "v" } },
      { "<C-n>", desc = "Add Next Match Cursor (vim-visual-multi)", mode = { "n", "v" } },
      { "<C-Up>", desc = "Add Cursor Above (vim-visual-multi)", mode = "n" },
      { "<C-Down>", desc = "Add Cursor Below (vim-visual-multi)", mode = "n" },
    },

    config = function(_, opts) require("which-key").setup(opts) end,
  },
}
