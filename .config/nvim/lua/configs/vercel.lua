local M = {}

local function wrap_cmd_keep_open(cmd)
  return string.format(
    [[%s; code=$?; echo; if [ $code -eq 0 ]; then echo 'Process finished successfully.'; else echo "Process exited with code $code."; fi; printf 'Press Enter to close...'; read _]],
    cmd
  )
end

local function open_float_term(cmd, title)
  local width = math.floor(vim.o.columns * 0.85)
  local height = math.floor(vim.o.lines * 0.85)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local buf = nil
  local win = nil

  local function close()
    if win and vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    if buf and vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
  end

  buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")

  win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
  })

  vim.api.nvim_win_set_option(win, "winblend", 0)
  vim.api.nvim_win_set_option(win, "cursorline", false)

  if title and title ~= "" then pcall(vim.api.nvim_win_set_option, win, "winbar", " " .. title) end

  local term_opts = {
    on_exit = function()
      vim.defer_fn(function()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
      end, 100)
    end,
  }

  vim.fn.termopen({ vim.o.shell, "-c", wrap_cmd_keep_open(cmd) }, term_opts)
  vim.cmd "startinsert"
end

local function run_action(cmd, title) open_float_term(cmd, title) end

local function prompt_for_target(prompt_title, prompt_text, cb)
  vim.ui.input({
    prompt = prompt_text,
    title = prompt_title,
  }, function(input)
    if not input or vim.trim(input) == "" then
      vim.notify("Action cancelled: no target provided", vim.log.levels.WARN)
      return
    end
    cb(vim.trim(input))
  end)
end

local function normalize_deployments(decoded)
  if type(decoded) ~= "table" then return {} end

  if vim.tbl_islist(decoded) then return decoded end

  if type(decoded.deployments) == "table" and vim.tbl_islist(decoded.deployments) then return decoded.deployments end

  return {}
end

local function with_scheme(url)
  if not url or url == "" then return "" end
  if url:match "^https?://" then return url end
  return "https://" .. url
end

M.pick_deployment = function()
  local handle = io.popen("vercel ls --output json 2>/dev/null", "r")
  if not handle then
    vim.notify("Failed to list deployments", vim.log.levels.ERROR)
    return
  end

  local output = handle:read "*a"
  handle:close()

  if not output or output == "" then
    vim.notify("No deployments found or Vercel not linked", vim.log.levels.WARN)
    return
  end

  local ok, decoded = pcall(vim.json.decode, output)
  if not ok or not decoded then
    vim.notify("Failed to parse deployments", vim.log.levels.ERROR)
    return
  end

  local deployments = {}
  for _, dep in ipairs(normalize_deployments(decoded)) do
    local state = dep.state or "READY"
    local url = dep.url or "N/A"
    local created_ts = tonumber(dep.created)
    local created = created_ts and os.date("%Y-%m-%d %H:%M", created_ts / 1000) or "unknown"
    table.insert(deployments, {
      url = url,
      state = state,
      created = created,
      name = dep.name or url,
      inspector = dep.inspectorUrl or "",
      alias = dep.alias and table.concat(dep.alias, ", ") or "",
    })
  end

  if #deployments == 0 then
    vim.notify("No deployments found", vim.log.levels.WARN)
    return
  end

  local picker = require "telescope.pickers"
  local finders = require "telescope.finders"
  local actions = require "telescope.actions"
  local conf = require("telescope.config").values
  local action_state = require "telescope.actions.state"
  local previewers = require "telescope.previewers"
  local themes = require "telescope.themes"

  local function format_deployment(dep)
    local state_icon = dep.state == "READY" and "󰓬" or dep.state == "BUILDING" and "󰠮" or "󰀂"
    return {
      url = dep.url,
      display = string.format("%s %s  %s  %s", state_icon, dep.name, dep.created, dep.state),
      name = dep.name,
      state = dep.state,
      created = dep.created,
      inspector = dep.inspector,
      alias = dep.alias,
    }
  end

  picker
    .new(
      themes.get_dropdown {
        previewer = true,
        layout_config = { width = 0.92, height = 0.9 },
      },
      {
        prompt_title = "󰟊 Vercel Deployments",
        finder = finders.new_table {
          results = vim.tbl_map(format_deployment, deployments),
          entry_maker = function(entry)
            return {
              value = entry,
              ordinal = entry.name .. " " .. entry.state,
              display = entry.display,
            }
          end,
        },
        sorter = conf.generic_sorter {},
        previewer = previewers.new_buffer_previewer {
          define_preview = function(self, entry)
            local value = entry.value
            local details = {
              "Vercel Deployment",
              "",
              "Name:      " .. value.name,
              "State:     " .. value.state,
              "Created:   " .. value.created,
              "URL:       " .. value.url,
              "Inspector: " .. (value.inspector ~= "" and value.inspector or "N/A"),
              "Alias:     " .. (value.alias ~= "" and value.alias or "N/A"),
              "",
              "<CR> copy url   <C-o> open url   <C-l> logs",
            }
            vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, details)
          end,
        },
        attach_mappings = function(prompt_bufnr, map)
          local function get_selection()
            local selection = action_state.get_selected_entry()
            return selection and selection.value or nil
          end

          actions.select_default:replace(function()
            local selection = action_state.get_selected_entry()
            actions.close(prompt_bufnr)
            if selection and selection.value then
              vim.fn.setreg("+", selection.value.url)
              vim.notify("Copied to clipboard: " .. selection.value.url, vim.log.levels.INFO)
            end
          end)

          local function open_selected_url()
            local selection = get_selection()
            if not selection then return end
            local url = with_scheme(selection.url)
            if url == "" then
              vim.notify("No URL available for selected deployment", vim.log.levels.WARN)
              return
            end
            actions.close(prompt_bufnr)
            vim.ui.open(url)
          end

          local function show_selected_logs()
            local selection = get_selection()
            if not selection then return end
            actions.close(prompt_bufnr)
            run_action("vercel logs " .. vim.fn.shellescape(selection.url), "Vercel: Deployment Logs")
          end

          map({ "i", "n" }, "<C-o>", open_selected_url)
          map({ "i", "n" }, "<C-l>", show_selected_logs)
          return true
        end,
      }
    )
    :find()
end

M.open = function()
  local pickers = require "telescope.pickers"
  local finders = require "telescope.finders"
  local actions = require "telescope.actions"
  local action_state = require "telescope.actions.state"
  local conf = require("telescope.config").values
  local previewers = require "telescope.previewers"
  local themes = require "telescope.themes"

  local action_items = {
    { icon = "󰓬", label = "Deploy Preview", command = "vercel", help = "Create a preview deployment" },
    { icon = "󰦔", label = "Deploy Production", command = "vercel --prod", help = "Deploy directly to production" },
    { icon = "󱞁", label = "Dev Server", command = "vercel dev", help = "Run Vercel local development" },
    { icon = "󰌹", label = "Link Project", command = "vercel link", help = "Link local folder to Vercel project" },
    {
      icon = "󰘦",
      label = "Inspect Deployment",
      command = "vercel inspect",
      help = "Inspect deployment by URL/ID (asks target)",
    },
    {
      icon = "󰒓",
      label = "Environment Variables",
      command = "vercel env",
      help = "Manage project environment variables",
    },
    {
      icon = "󰌱",
      label = "View Logs",
      command = "vercel logs",
      help = "Fetch logs by deployment URL/ID (asks target)",
    },
    {
      icon = "󰆴",
      label = "Remove Deployment",
      command = "vercel remove",
      help = "Delete deployment by URL/ID (asks target)",
    },
    { icon = "󰛳", label = "Domains", command = "vercel domains", help = "Manage domains" },
    { icon = "󰖂", label = "Certificates", command = "vercel certs", help = "Manage certificates" },
    {
      icon = "󰟊",
      label = "Browse Deployments",
      command = "__deployments__",
      help = "Open Telescope deployment browser",
    },
  }

  pickers
    .new(
      themes.get_dropdown {
        previewer = true,
        layout_config = { width = 0.75, height = 0.75 },
      },
      {
        prompt_title = "󰟊 Vercel Actions",
        finder = finders.new_table {
          results = action_items,
          entry_maker = function(entry)
            return {
              value = entry,
              ordinal = entry.label .. " " .. entry.command,
              display = string.format("%s  %-22s %s", entry.icon, entry.label, entry.help),
            }
          end,
        },
        sorter = conf.generic_sorter {},
        previewer = previewers.new_buffer_previewer {
          define_preview = function(self, entry)
            local value = entry.value
            local cmd_text = value.command == "__deployments__" and "(opens deployment picker)" or value.command
            local lines = {
              "Vercel Action",
              "",
              "Name:    " .. value.label,
              "Command: " .. cmd_text,
              "Info:    " .. value.help,
              "",
              "<CR> execute   <C-y> copy command",
            }
            vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
          end,
        },
        attach_mappings = function(prompt_bufnr, map)
          local function run_selected()
            local selection = action_state.get_selected_entry()
            if not selection or not selection.value then return end

            actions.close(prompt_bufnr)
            if selection.value.command == "__deployments__" then
              M.pick_deployment()
              return
            end

            if selection.value.command == "vercel logs" then
              prompt_for_target(
                "Vercel Logs",
                "Deployment URL or ID: ",
                function(target)
                  run_action("vercel logs " .. vim.fn.shellescape(target), "Vercel: " .. selection.value.label)
                end
              )
              return
            end

            if selection.value.command == "vercel inspect" then
              prompt_for_target(
                "Vercel Inspect",
                "Deployment URL or ID: ",
                function(target)
                  run_action("vercel inspect " .. vim.fn.shellescape(target), "Vercel: " .. selection.value.label)
                end
              )
              return
            end

            if selection.value.command == "vercel remove" then
              prompt_for_target(
                "Vercel Remove",
                "Deployment URL or ID: ",
                function(target)
                  run_action("vercel remove " .. vim.fn.shellescape(target), "Vercel: " .. selection.value.label)
                end
              )
              return
            end

            run_action(selection.value.command, "Vercel: " .. selection.value.label)
          end

          actions.select_default:replace(run_selected)

          local function copy_command()
            local selection = action_state.get_selected_entry()
            if not selection or not selection.value then return end
            if selection.value.command == "__deployments__" then
              vim.notify("This entry opens a picker, it has no direct command", vim.log.levels.INFO)
              return
            end
            vim.fn.setreg("+", selection.value.command)
            vim.notify("Copied to clipboard: " .. selection.value.command, vim.log.levels.INFO)
          end

          map({ "i", "n" }, "<C-y>", copy_command)
          return true
        end,
      }
    )
    :find()
end

M.deploy_preview = function() run_action("vercel", "Vercel: Deploy Preview") end

M.deploy_prod = function() run_action("vercel --prod", "Vercel: Deploy Production") end

M.dev = function() run_action("vercel dev", "Vercel: Dev Server") end

M.link = function() run_action("vercel link", "Vercel: Link Project") end

M.inspect = function() run_action("vercel inspect", "Vercel: Inspect Deployment") end

M.env = function() run_action("vercel env", "Vercel: Manage Env Variables") end

M.logs = function() run_action("vercel logs", "Vercel: View Deployment Logs") end

M.remove = function() run_action("vercel remove", "Vercel: Remove Deployment") end

M.domains = function() run_action("vercel domains", "Vercel: Manage Domains") end

M.certs = function() run_action("vercel certs", "Vercel: Manage Certificates") end

M.setup = function()
  vim.api.nvim_set_hl(0, "VercelIcon", { fg = "#000000", bg = "#ffffff", bold = true })

  if vim.fn.exists ":Vercel" == 0 then
    vim.api.nvim_create_user_command("Vercel", function() M.open() end, { desc = "Open Vercel Telescope UI" })
  end
end

return M
