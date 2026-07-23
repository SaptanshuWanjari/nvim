local M = {}

local function find_project_root()
  local bufnr = vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(bufnr)
  local start = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
  local pkg = vim.fs.find("package.json", { path = start, upward = true })[1]

  if pkg then return vim.fs.dirname(pkg) end
  return vim.fn.getcwd()
end

local function split_args(input)
  if not input or input == "" then return {} end
  return vim.split(vim.trim(input), "%s+", { trimempty = true })
end

local function open_terminal(cmd, cwd)
  local width = math.floor(vim.o.columns * 0.82)
  local height = math.floor(vim.o.lines * 0.78)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    border = "rounded",
    style = "minimal",
    title = " shadcn ",
    title_pos = "center",
  })

  vim.api.nvim_win_set_buf(win, buf)
  vim.bo[buf].bufhidden = "wipe"

  vim.fn.termopen(cmd, {
    cwd = cwd,
    on_exit = function(_, code)
      local level = code == 0 and vim.log.levels.INFO or vim.log.levels.WARN
      vim.schedule(function()
        vim.notify(string.format("shadcn exited with code %d", code), level, { title = "shadcn" })
      end)
    end,
  })

  vim.keymap.set("n", "<Esc>", function()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end, { buffer = buf, silent = true, desc = "Close shadcn terminal window" })
  vim.keymap.set("t", "<C-c>", function()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end, { buffer = buf, silent = true, desc = "Close shadcn terminal window" })

  vim.cmd("startinsert")
end

function M.run(args)
  local cwd = find_project_root()
  local cmd = { "npx", "shadcn@latest" }
  vim.list_extend(cmd, args or {})
  open_terminal(cmd, cwd)
end

function M.add(components)
  local args = { "add" }
  vim.list_extend(args, components or {})
  M.run(args)
end

function M.add_prompt()
  vim.ui.input({
    prompt = "shadcn add components (space-separated): ",
  }, function(input)
    if input == nil then return end
    M.add(split_args(input))
  end)
end

function M.init(defaults)
  local args = { "init" }
  if defaults then table.insert(args, "-y") end
  M.run(args)
end

function M.setup_commands()
  vim.api.nvim_create_user_command("ShadcnCLI", function(opts)
    M.run(split_args(opts.args))
  end, { nargs = "*", desc = "Run shadcn CLI" })

  vim.api.nvim_create_user_command("ShadcnAdd", function(opts)
    if opts.args == "" then
      M.add_prompt()
      return
    end
    M.add(split_args(opts.args))
  end, { nargs = "*", desc = "Run npx shadcn@latest add" })

  vim.api.nvim_create_user_command("ShadcnAddPrompt", function()
    M.add_prompt()
  end, { desc = "Prompt and run npx shadcn@latest add" })

  vim.api.nvim_create_user_command("ShadcnInit", function(opts)
    M.run(vim.list_extend({ "init" }, split_args(opts.args)))
  end, { nargs = "*", desc = "Run npx shadcn@latest init" })
end

return M
