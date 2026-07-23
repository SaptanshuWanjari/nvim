-- This file runs last in the setup process.
local nomap = vim.keymap.del

local function patch_telescope_ts_highlighter()
  local ok, preview_utils = pcall(require, "telescope.previewers.utils")
  if not ok or type(preview_utils) ~= "table" then return end
  if preview_utils._ts_highlighter_compat_patched then return end
  if type(preview_utils.ts_highlighter) ~= "function" then return end

  local orig = preview_utils.ts_highlighter
  preview_utils.ts_highlighter = function(bufnr, ft)
    local ok_ts, result = pcall(orig, bufnr, ft)
    if ok_ts then return result end
    return false
  end
  preview_utils._ts_highlighter_compat_patched = true
end

vim.api.nvim_create_autocmd("User", {
  pattern = "LazyLoad",
  callback = function(ev)
    if ev.data == "telescope.nvim" then patch_telescope_ts_highlighter() end
  end,
})
vim.keymap.set("v", "<leader>cB", "c```bash\n\027pa\n```\027")
pcall(nomap, "n", "<leader>q")
pcall(nomap, "n", "<leader>Q")
pcall(nomap, "n", "<leader>c")
pcall(nomap, "n", "<leader>C")
-- Keep macro keys on their native behavior (record/playback).
pcall(nomap, "n", "q")
pcall(nomap, "n", "@")
-- Remove default NvChad mappings
pcall(nomap, "n", "<leader>n")
pcall(nomap, "n", "<leader>v")
-- Disable default <leader>b (new buffer) so which-key can use it as a prefix.
pcall(nomap, "n", "<leader>b")

-- Disable nvim-tree mappings (we use neo-tree).
pcall(nomap, "n", "<C-n>")
pcall(nomap, "n", "<leader>e")

-- vim.keymap.set("n", "<leader>tt", function() vim.cmd "terminal btop" end, { desc = "Open btop" })

local opts = {
  noremap = true,
  silent = true,
}

vim.api.nvim_create_user_command("NbPdf", function(command_opts)
  -- Resolve to absolute path in lua, before anything else
  local raw = command_opts.args ~= "" and command_opts.args or vim.fn.expand "%:p"
  local target = vim.fn.fnamemodify(vim.fn.expand(raw), ":p")

  if target == "" then
    vim.notify("No target file found", vim.log.levels.ERROR)
    return
  end
  if vim.fn.filereadable(target) == 0 then
    vim.notify("File not found: " .. target, vim.log.levels.ERROR)
    return
  end

  local ext = target:match "^.+%.(.+)$"
  if ext ~= "py" and ext ~= "ipynb" then
    vim.notify("NbPdf: file must be .py or .ipynb", vim.log.levels.ERROR)
    return
  end

  local nbpdf_path = vim.fn.system("zsh -lc 'which nbpdf' 2>/dev/null"):gsub("%s+$", "")
  if nbpdf_path == "" then nbpdf_path = vim.fn.expand "~/.local/bin/nbpdf" end
  if vim.fn.executable(nbpdf_path) == 0 then
    vim.notify("nbpdf not found at: " .. nbpdf_path, vim.log.levels.ERROR)
    return
  end

  local cwd = vim.fn.fnamemodify(target, ":h")
  local fname = vim.fn.fnamemodify(target, ":t")

  vim.notify("NbPdf: starting → " .. fname, vim.log.levels.INFO)

  local stderr_lines = {}

  -- Both paths are now absolute — single-quote escape handles spaces
  local shell_cmd = string.format("'%s' '%s'", nbpdf_path:gsub("'", "'\\''"), target:gsub("'", "'\\''"))

  vim.fn.jobstart({ "zsh", "--login", "-c", shell_cmd }, {
    cwd = cwd,
    stdout_buffered = false,
    stderr_buffered = false,

    on_stdout = function(_, data)
      for _, line in ipairs(data) do
        line = line:gsub("%s+$", "")
        if line ~= "" then vim.schedule(function() vim.notify(line, vim.log.levels.INFO) end) end
      end
    end,

    on_stderr = function(_, data)
      for _, line in ipairs(data) do
        line = line:gsub("%s+$", "")
        if line ~= "" then table.insert(stderr_lines, line) end
      end
    end,

    on_exit = function(_, code)
      vim.schedule(function()
        if code == 0 then
          local pdf = target:gsub("%.py$", ""):gsub("%.ipynb$", "") .. ".pdf"
          vim.notify("✔ PDF ready → " .. pdf, vim.log.levels.INFO)
        else
          if #stderr_lines > 0 then
            vim.notify("✖ nbpdf failed:\n" .. table.concat(stderr_lines, "\n"), vim.log.levels.ERROR)
          else
            vim.notify("✖ nbpdf failed (exit " .. code .. ")", vim.log.levels.ERROR)
          end
        end
      end)
    end,
  })
end, {
  nargs = "?",
  complete = "file",
  desc = "Run full nbpdf pipeline: .py/.ipynb → executed notebook → PDF",
})

vim.cmd "cabbrev N2P NbPdf"

local py_files = function()
  return vim.fn.glob("**/*.py", false, true)
end

local nb_files = function()
  return vim.fn.glob("**/*.ipynb", false, true)
end

vim.api.nvim_create_user_command("PyToNotebook", function(command_opts)
  local target = command_opts.args ~= "" and vim.fn.expand(command_opts.args) or vim.fn.expand "%:p"

  if target == "" then
    vim.notify("No target file found", vim.log.levels.ERROR)
    return
  end

  if vim.fn.filereadable(target) == 0 then
    vim.notify("File not found: " .. target, vim.log.levels.ERROR)
    return
  end

  if vim.fn.executable "jupytext" == 0 then
    vim.notify("Missing dependency: jupytext", vim.log.levels.ERROR)
    return
  end

  if vim.fn.executable "jupyter" == 0 then
    vim.notify("Missing dependency: jupyter", vim.log.levels.ERROR)
    return
  end

  local notebook_path = target:gsub("%.py$", ".ipynb")
  if notebook_path == target then notebook_path = target .. ".ipynb" end

  local cmd = string.format(
    "jupytext --to notebook %s && jupyter nbconvert --to notebook %s --inplace",
    vim.fn.shellescape(target),
    vim.fn.shellescape(notebook_path)
  )

  vim.fn.system(cmd)
  if vim.v.shell_error ~= 0 then
    vim.notify("Notebook conversion failed", vim.log.levels.ERROR)
    return
  end

  vim.notify("Notebook generated: " .. notebook_path, vim.log.levels.INFO)
end, {
  nargs = "?",
  complete = py_files,
  desc = "Convert a script to notebook with jupytext and nbconvert",
})

vim.api.nvim_create_user_command("NotebookToPy", function(command_opts)
  local target = command_opts.args ~= "" and vim.fn.expand(command_opts.args) or vim.fn.expand "%:p"

  if target == "" then
    vim.notify("No target file found", vim.log.levels.ERROR)
    return
  end

  if vim.fn.filereadable(target) == 0 then
    vim.notify("File not found: " .. target, vim.log.levels.ERROR)
    return
  end

  if vim.fn.executable "jupytext" == 0 then
    vim.notify("Missing dependency: jupytext", vim.log.levels.ERROR)
    return
  end

  if vim.fn.executable "jupyter" == 0 then
    vim.notify("Missing dependency: jupyter", vim.log.levels.ERROR)
    return
  end

  local py_path = target:gsub("%.ipynb$", ".py")
  if py_path == target then py_path = target .. ".py" end

  local out_dir = vim.fn.fnamemodify(py_path, ":h")
  local out_base = vim.fn.fnamemodify(py_path, ":t:r")

  local cmd = string.format(
    "jupytext --to py %s && jupyter nbconvert --to python %s --output %s --output-dir %s",
    vim.fn.shellescape(target),
    vim.fn.shellescape(target),
    vim.fn.shellescape(out_base),
    vim.fn.shellescape(out_dir)
  )

  vim.fn.system(cmd)
  if vim.v.shell_error ~= 0 then
    vim.notify("Python conversion failed", vim.log.levels.ERROR)
    return
  end

  vim.notify("Python script generated: " .. py_path, vim.log.levels.INFO)
end, {
  nargs = "?",
  complete = nb_files,
  desc = "Convert a notebook to Python with jupytext and nbconvert",
})

-- Command aliases for faster typing
vim.cmd "cabbrev P2N PyToNotebook"
vim.cmd "cabbrev N2P NotebookToPy"

vim.keymap.set("i", "<leader><CR>", function() return require("core.smart-enter").smart_enter_eol() end, {
  noremap = true,
  expr = true,
  desc = "Smart EOL new line (auto semicolon/colon)",
})

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", {
  desc = "moves lines down in visual selection",
})
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", {
  desc = "moves lines up in visual selection",
})

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz", {
  desc = "move down in buffer with cursor centered",
})
vim.keymap.set("n", "<C-u>", "<C-u>zz", {
  desc = "move up in buffer with cursor centered",
})

-- vim.keymap.set("n", "1", "$", opts)

vim.keymap.set("n", "p", "<nop>", opts)
vim.keymap.set("n", "P", "<nop>", opts)
vim.keymap.set("v", "p", "<nop>", opts)
vim.keymap.set("v", "P", "<nop>", opts)

vim.keymap.set("i", "jj", "<Esc>")
vim.keymap.set("n", "d", '"_d', opts)
vim.keymap.set("v", "d", '"_d', opts)
vim.keymap.set("n", "c", '"_c', opts)
vim.keymap.set("v", "c", '"_c', opts)
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set("n", "<Tab>", ">>", opts)
vim.keymap.set("n", "<S-Tab>", "<<", opts)

vim.keymap.set("v", "<Tab>", "<gv", opts)
vim.keymap.set("v", "<S-Tab>", "<gv", opts)

vim.keymap.set("x", "<leader>p", [["_dp]])
vim.keymap.set("v", "<C-p>", '"_dp', opts)

vim.keymap.set("i", "<C-c>", '<Esc>"+yiw', opts)
vim.keymap.set("i", "<C-v>", "<C-r>+", opts)
vim.keymap.set("i", "<C-x>", '<Esc>"+dd i', opts)

vim.keymap.set("i", "<C-S-Left>", "<Esc>vb", opts)
vim.keymap.set("i", "<C-S-Right>", "<Esc>ve", opts)

vim.keymap.set("i", "<S-Left>", "<Esc>v<Left>", opts)
vim.keymap.set("i", "<S-Right>", "<Esc>v<Right>", opts)
vim.keymap.set("i", "<S-Up>", "<Esc>v<Up>", opts)
vim.keymap.set("i", "<S-Down>", "<Esc>v<Down>", opts)

vim.keymap.set("n", "<C-c>", ":nohl<CR>", {
  desc = "Clear search hl",
  silent = true,
})

-- Comment-box mappings
vim.keymap.set({ "n", "v" }, "<Leader>cb", "<Cmd>CBllbox<CR>", { desc = "Comment Box Left" })
vim.keymap.set({ "n", "v" }, "<Leader>cc", "<Cmd>CBacbox<CR>", { desc = "Comment Box Center" })
vim.keymap.set({ "n", "v" }, "<Leader>ct", "<Cmd>CBllline<CR>", { desc = "Comment Titled Line" })

vim.keymap.set("n", "<Leader>cl", "<Cmd>CBcline<CR>", { desc = "Comment Line" })
vim.keymap.set("i", "<M-l>", "<Cmd>CBcline<CR>", { desc = "Comment Line (Insert)" })

vim.keymap.set({ "n", "v" }, "<Leader>cd", "<Cmd>CBd<CR>", { desc = "Delete Comment Box" })

vim.keymap.set("n", "<leader>la", function()
  local ok, actions_preview = pcall(require, "actions-preview")
  if ok then
    actions_preview.code_actions()
    return
  end

  vim.lsp.buf.code_action()
end, {
  desc = "LSP code action preview",
})

vim.api.nvim_create_user_command("ESLintFixAll", function()
  local filepath = vim.fn.expand "%:p"
  if filepath == "" then
    vim.notify("No file to fix", vim.log.levels.ERROR)
    return
  end

  local project_root = vim.fs.root(filepath, { "package.json", ".git", "eslint.config.mjs", "eslint.config.js" })
  if not project_root then project_root = vim.fn.fnamemodify(filepath, ":h") end

  local cmd = string.format("cd '%s' && ./node_modules/.bin/eslint --fix '%s'", project_root, filepath)
  local result = vim.fn.system(cmd)
  if vim.v.shell_error == 0 then
    vim.notify("ESLint: Fixed all errors", vim.log.levels.INFO)
    vim.cmd "edit"
  else
    vim.notify("ESLint error:\n" .. result, vim.log.levels.ERROR)
  end
end, {
  nargs = 0,
  desc = "Fix all ESLint errors in current file",
})

vim.keymap.set("n", "<leader>le", "<cmd>ESLintFixAll<CR>", {
  desc = "Fix all ESLint errors",
})

vim.keymap.set("n", "<leader>rw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
  desc = "Replace word cursor is on globally",
})
vim.keymap.set("n", "<leader>fx", "<cmd>!chmod +x <CR>", {
  silent = true,
  desc = "Make file executable",
})

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when copying text",
  group = vim.api.nvim_create_augroup("Kickstart-highlight-yank", {
    clear = true,
  }),
  callback = function() vim.highlight.on_yank() end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  desc = "Stop active LSP clients on exit",
  group = vim.api.nvim_create_augroup("UserLspShutdownOnExit", {
    clear = true,
  }),
  callback = function()
    for _, client in ipairs(vim.lsp.get_clients()) do
      if client and not client:is_stopped() then pcall(vim.lsp.stop_client, client.id, false) end
    end

    vim.wait(800, function()
      for _, client in ipairs(vim.lsp.get_clients()) do
        if client and not client:is_stopped() then return false end
      end
      return true
    end, 50)

    for _, client in ipairs(vim.lsp.get_clients()) do
      if client and not client:is_stopped() then pcall(vim.lsp.stop_client, client.id, true) end
    end
  end,
})

vim.keymap.set("n", "<C-Up>", "<cmd>resize +5<CR>", {
  desc = "Increase window height",
})
vim.keymap.set("n", "<C-Down>", "<cmd>resize -5<CR>", {
  desc = "Decrease window height",
})
vim.keymap.set("n", "<C-Right>", "<cmd>vertical resize +5<CR>", {
  desc = "Increase window width",
})
vim.keymap.set("n", "<C-Left>", "<cmd>vertical resize -5<CR>", {
  desc = "Decrease window width",
})

-- Zoxide integration with Telescope
vim.keymap.set("n", "<leader>z", "<cmd>Telescope zoxide list<cr>", {
  desc = "Zoxide directory list",
})

local isLspDiagnosticsVisible = true
vim.keymap.set("n", "<leader>lx", function()
  isLspDiagnosticsVisible = not isLspDiagnosticsVisible
  vim.diagnostic.config {
    virtual_text = isLspDiagnosticsVisible,
    underline = isLspDiagnosticsVisible,
  }
end, {
  desc = "Toggle LSP diagnostics",
})

-- Helper function to open floating terminal
local function open_float_term(cmd)
  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.9)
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
  })

  vim.api.nvim_win_set_buf(win, buf)

  local function close_float()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
  end

  vim.keymap.set("t", "q", close_float, { buffer = buf, silent = true })

  -- Keep terminal open for visibility of output/errors.
  local wrapped_cmd = string.format("%s; echo; echo 'Process finished. Press Enter to close...'; read", cmd)

  vim.fn.termopen({ vim.o.shell, "-c", wrapped_cmd }, {
    on_exit = close_float,
  })
  vim.cmd "startinsert"
end

-- NuShell CSV viewer
vim.api.nvim_create_user_command("NuOpen", function(opts)
  if vim.fn.executable "nu" == 0 then
    vim.notify("nushell (nu) not found in PATH", vim.log.levels.ERROR)
    return
  end
  local file = opts.args ~= "" and vim.fn.expand(opts.args) or vim.fn.expand "%:p"
  if file == "" or vim.fn.filereadable(file) == 0 then
    vim.notify("No valid file", vim.log.levels.ERROR)
    return
  end
  local cmd = string.format("nu -c %s", vim.fn.shellescape("open " .. vim.fn.shellescape(file)))
  open_float_term(cmd)
end, { nargs = "?", complete = "file", desc = "Open file with NuShell in floating terminal" })

-- Telescope CSV picker → open with NuShell in floating terminal
vim.keymap.set("n", "<leader>fc", function()
  if vim.fn.executable "nu" == 0 then
    vim.notify("nushell (nu) not found", vim.log.levels.ERROR)
    return
  end
  require("telescope.builtin").find_files {
    prompt_title = "CSV Files",
    find_command = { "find", ".", "-type", "f", "-name", "*.csv" },
    attach_mappings = function(prompt_bufnr, map)
      local actions = require "telescope.actions"
      local action_state = require "telescope.actions.state"
      map("i", "<CR>", function()
        local selection = action_state.get_selected_entry()
        actions.close(prompt_bufnr)
        if selection then
          local file = selection.path or selection[1]
          if file then
            local cmd = string.format("nu -c %s", vim.fn.shellescape("open " .. vim.fn.shellescape(file)))
            open_float_term(cmd)
          end
        end
      end)
      return true
    end,
  }
end, { desc = "CSV: Open with NuShell" })

local function is_runnable_file_buffer(bufnr)
  if not bufnr or bufnr < 1 or not vim.api.nvim_buf_is_valid(bufnr) then return false end
  if vim.bo[bufnr].buftype ~= "" then return false end

  local name = vim.api.nvim_buf_get_name(bufnr)
  return name ~= "" and vim.fn.filereadable(name) == 1
end

local function get_run_target_buf()
  local current = vim.api.nvim_get_current_buf()
  if is_runnable_file_buffer(current) then return current end

  local alternate = vim.fn.bufnr "#"
  if is_runnable_file_buffer(alternate) then return alternate end

  for _, info in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if is_runnable_file_buffer(info.bufnr) then return info.bufnr end
  end
end

local function get_java_package_name(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)
  for _, line in ipairs(lines) do
    local pkg_match = line:match "^%s*package%s+([^;]+);"
    if pkg_match then return pkg_match:gsub("%s+", "") end
  end
  return ""
end

local function infer_java_package_root(filepath, package_name)
  if package_name == "" then return vim.fn.fnamemodify(filepath, ":p:h") end

  local root = vim.fn.fnamemodify(filepath, ":p:h")
  local parts = vim.split(package_name, ".", { plain = true })

  for idx = #parts, 1, -1 do
    if vim.fn.fnamemodify(root, ":t") ~= parts[idx] then return nil end
    root = vim.fn.fnamemodify(root, ":h")
  end

  return root
end

local function make_java_cache_dir(filepath)
  local key = filepath:gsub("[^%w%-_%.]", "_")
  return vim.fn.stdpath "cache" .. "/java-run/" .. key
end

-- Robust Java runner logic
local function get_java_run_cmd(bufnr, opts)
  opts = opts or {}
  local filepath = vim.api.nvim_buf_get_name(bufnr)
  local project_marker = vim.fs.find({ "gradlew", "mvnw", "pom.xml", "build.gradle", ".git" }, {
    upward = true,
    path = filepath,
  })[1]
  local project_root = project_marker and vim.fs.dirname(project_marker) or nil

  local src_match = vim.fs.find({ "src/main/java", "src" }, {
    upward = true,
    path = filepath,
  })[1]
  local src_root = src_match and vim.fs.dirname(src_match) or nil
  if src_root then
    if vim.fn.isdirectory(src_root .. "/src/main/java") == 1 then
      src_root = src_root .. "/src/main/java"
    elseif vim.fn.isdirectory(src_root .. "/src") == 1 then
      src_root = src_root .. "/src"
    end
  end

  local package_name = get_java_package_name(bufnr)
  local class_name = vim.fn.fnamemodify(filepath, ":t:r")
  local fqcn = package_name ~= "" and (package_name .. "." .. class_name) or class_name

  local is_build_project = project_marker and project_marker:match "(gradlew|mvnw|pom.xml|build.gradle)$"
  if is_build_project then
    if not src_root then src_root = project_root end
    local find_compile = "find . -name '*.java' > sources.txt && javac -d . @sources.txt && rm sources.txt"
    if opts.compile_only then return string.format("cd %s && %s", vim.fn.shellescape(src_root), find_compile) end
    return string.format("cd %s && %s && java %s", vim.fn.shellescape(src_root), find_compile, vim.fn.shellescape(fqcn))
  end

  local compile_root = infer_java_package_root(filepath, package_name) or vim.fn.fnamemodify(filepath, ":p:h")
  local source_file = filepath
  if vim.startswith(filepath, compile_root .. "/") then source_file = filepath:sub(#compile_root + 2) end

  local out_dir = make_java_cache_dir(filepath)
  local compile_cmd = string.format(
    "mkdir -p %s && javac -d %s %s",
    vim.fn.shellescape(out_dir),
    vim.fn.shellescape(out_dir),
    vim.fn.shellescape(source_file)
  )

  if opts.compile_only then return string.format("cd %s && %s", vim.fn.shellescape(compile_root), compile_cmd) end

  return string.format(
    "cd %s && %s && java -cp %s %s",
    vim.fn.shellescape(compile_root),
    compile_cmd,
    vim.fn.shellescape(out_dir),
    vim.fn.shellescape(fqcn)
  )
end

-- General runner (floating terminal)
vim.keymap.set("n", "<leader>R", function()
  local target_buf = get_run_target_buf()
  if not target_buf then
    vim.notify("No runnable file buffer found", vim.log.levels.WARN)
    return
  end

  vim.api.nvim_buf_call(target_buf, function() vim.cmd "silent! write" end)

  local ft = vim.bo[target_buf].filetype
  local filepath = vim.api.nvim_buf_get_name(target_buf)
  local filename = vim.fn.shellescape(filepath)
  local filename_noext = vim.fn.shellescape(vim.fn.fnamemodify(filepath, ":r"))
  local cwd = vim.fn.fnamemodify(filepath, ":p:h")

  local cmd = ""

  if ft == "python" then
    local venv = os.getenv "VIRTUAL_ENV"
    local py_exec = venv and (venv .. "/bin/python") or "python3"
    cmd = vim.fn.shellescape(py_exec) .. " " .. filename
  elseif ft == "javascript" then
    cmd = "node " .. filename
  elseif ft == "typescript" or ft == "typescriptreact" then
    if vim.fn.executable "npx" == 1 then
      cmd = "npx --yes tsx " .. filename
    elseif vim.fn.executable "bun" == 1 then
      cmd = "bun " .. filename
    elseif vim.fn.executable "deno" == 1 then
      cmd = "deno run -A " .. filename
    elseif vim.fn.executable "tsx" == 1 then
      cmd = "tsx " .. filename
    else
      vim.notify("No TypeScript runtime found (bun/deno/tsx/npx)", vim.log.levels.WARN)
      return
    end
  elseif ft == "c" then
    cmd = "gcc " .. filename .. " -o " .. filename_noext .. " && " .. filename_noext
  elseif ft == "cpp" then
    cmd = "g++ " .. filename .. " -o " .. filename_noext .. " && " .. filename_noext
  elseif ft == "java" then
    cmd = get_java_run_cmd(target_buf)
  elseif ft == "sh" then
    cmd = "bash " .. filename
  elseif ft == "go" then
    cmd = "go run " .. filename
  elseif ft == "lua" then
    cmd = "lua " .. filename
  elseif ft == "rust" then
    cmd = "cd " .. vim.fn.shellescape(cwd) .. " && cargo run"
  end

  if cmd ~= "" then
    open_float_term(cmd)
  else
    vim.notify("No runner configured for filetype: " .. ft, vim.log.levels.WARN)
  end
end, {
  desc = "Run current file (floating terminal)",
})

-- Unified Python mappings (<leader>P)

-- [R]un
vim.keymap.set("n", "<leader>Pr", function()
  vim.cmd "silent! write"
  local filename = vim.fn.expand "%"
  local venv = os.getenv "VIRTUAL_ENV"
  local py_exec = venv and (venv .. "/bin/python") or "python3"
  local cmd = vim.fn.shellescape(py_exec) .. " " .. vim.fn.shellescape(filename)
  open_float_term(cmd)
end, {
  desc = "Python: Run File",
})

-- [V]irtual Environment
vim.keymap.set("n", "<leader>Pvs", "<cmd>VenvSelect<cr>", {
  desc = "Python: Select Venv",
})
vim.keymap.set("n", "<leader>Pvc", "<cmd>VenvSelectCached<cr>", {
  desc = "Python: Select Venv (Cached)",
})

-- [T]esting (Neotest)
vim.keymap.set("n", "<leader>Ptn", function() require("neotest").run.run() end, {
  desc = "Python: Run Nearest Test",
})
vim.keymap.set("n", "<leader>Ptf", function() require("neotest").run.run(vim.fn.expand "%") end, {
  desc = "Python: Run Test File",
})
vim.keymap.set("n", "<leader>Pts", function() require("neotest").summary.toggle() end, {
  desc = "Python: Toggle Test Summary",
})
vim.keymap.set("n", "<leader>Pto", function()
  require("neotest").output.open {
    enter = true,
  }
end, {
  desc = "Python: Show Test Output",
})

-- [D]ebugging (DAP)
vim.keymap.set("n", "<leader>Pdb", "<cmd>DapToggleBreakpoint<cr>", {
  desc = "Python: Toggle Breakpoint",
})
vim.keymap.set("n", "<leader>Pdc", "<cmd>DapContinue<cr>", {
  desc = "Python: Debug Start/Continue",
})
vim.keymap.set("n", "<leader>Pdi", "<cmd>DapStepInto<cr>", {
  desc = "Python: Debug Step Into",
})
vim.keymap.set("n", "<leader>Pdo", "<cmd>DapStepOver<cr>", {
  desc = "Python: Debug Step Over",
})
vim.keymap.set("n", "<leader>Pdt", function() require("dap").terminate() end, {
  desc = "Python: Debug Terminate",
})
vim.keymap.set("n", "<leader>Pdu", function() require("dapui").toggle() end, {
  desc = "Python: Toggle Debug UI",
})

-- Unified Java mappings (<leader>J)

-- [R]un
vim.keymap.set("n", "<leader>Jr", function()
  local target_buf = get_run_target_buf()
  if not target_buf or vim.bo[target_buf].filetype ~= "java" then
    vim.notify("No Java file buffer found", vim.log.levels.WARN)
    return
  end
  vim.api.nvim_buf_call(target_buf, function() vim.cmd "silent! write" end)
  local cmd = get_java_run_cmd(target_buf)
  open_float_term(cmd)
end, {
  desc = "Java: Run Main (Float)",
})

-- [C]ompile
vim.keymap.set("n", "<leader>Jc", function()
  local target_buf = get_run_target_buf()
  if not target_buf or vim.bo[target_buf].filetype ~= "java" then
    vim.notify("No Java file buffer found", vim.log.levels.WARN)
    return
  end
  vim.api.nvim_buf_call(target_buf, function() vim.cmd "silent! write" end)
  local cmd = get_java_run_cmd(target_buf, { compile_only = true })
  open_float_term(cmd)
end, {
  desc = "Java: Compile",
})

-- [R]efactor / Actions
vim.keymap.set("n", "<leader>rn", function() return ":IncRename " .. vim.fn.expand "<cword>" end, {
  expr = true,
  desc = "Incremental Rename",
})

-- Git LazyGit (lgg, lgf)
vim.keymap.set("n", "<leader>lgg", "<cmd>LazyGit<CR>", {
  desc = "LazyGit",
})
vim.keymap.set("n", "<leader>lgf", "<cmd>LazyGitCurrentFile<CR>", {
  desc = "LazyGit Current File",
})

-- Git commands
vim.keymap.set("n", "<leader>ga", function()
  local result = vim.fn.system "git add ."
  if vim.v.shell_error == 0 then
    vim.notify("Git: All changes staged", vim.log.levels.INFO)
  else
    vim.notify("Git add failed: " .. result, vim.log.levels.ERROR)
  end
end, {
  desc = "Git Add All",
})

vim.keymap.set("n", "<leader>gc", function()
  vim.ui.input({
    prompt = "Commit message: ",
  }, function(msg)
    if msg and msg ~= "" then
      local result = vim.fn.system("git commit -m " .. vim.fn.shellescape(msg))
      if vim.v.shell_error == 0 then
        vim.notify("Git: Committed successfully", vim.log.levels.INFO)
      else
        vim.notify("Git commit failed: " .. result, vim.log.levels.ERROR)
      end
    end
  end)
end, {
  desc = "Git Commit",
})

vim.keymap.set("n", "<leader>gp", function()
  vim.notify("Git: Pulling...", vim.log.levels.INFO)
  local result = vim.fn.system "git pull"
  if vim.v.shell_error == 0 then
    vim.notify("Git: Pull successful", vim.log.levels.INFO)
  else
    vim.notify("Git pull failed: " .. result, vim.log.levels.ERROR)
  end
end, {
  desc = "Git Pull",
})

vim.keymap.set("n", "<leader>gP", function()
  vim.notify("Git: Pushing...", vim.log.levels.INFO)
  local result = vim.fn.system "git push"
  if vim.v.shell_error == 0 then
    vim.notify("Git: Push successful", vim.log.levels.INFO)
  else
    vim.notify("Git push failed: " .. result, vim.log.levels.ERROR)
  end
end, {
  desc = "Git Push",
})

-- Git Telescope
vim.keymap.set("n", "<leader>gs", function() require("telescope.builtin").git_status() end, {
  desc = "Git Status",
})
vim.keymap.set("n", "<leader>gl", function() require("telescope.builtin").git_commits() end, {
  desc = "Git Log",
})
vim.keymap.set("n", "<leader>gb", function() require("telescope.builtin").git_branches() end, {
  desc = "Git Branches",
})
vim.keymap.set("n", "<leader>gd", function() require("telescope.builtin").git_diffs() end, {
  desc = "Git Diff",
})

vim.keymap.set("v", "<Tab>", ">gv", { silent = true, desc = "Indent selection" })
vim.keymap.set("v", "<S-Tab>", "<gv", { silent = true, desc = "De-indent selection" })

-- Indent/de-indent in normal mode
vim.keymap.set("n", "<Tab>", ">>", { silent = true, desc = "Indent line" })
vim.keymap.set("n", "<S-Tab>", "<<", { silent = true, desc = "De-indent line" })

vim.keymap.set("n", "<F5>", function() require("dap").continue() end)
vim.keymap.set("n", "<F10>", function() require("dap").step_over() end)
vim.keymap.set("n", "<F11>", function() require("dap").step_into() end)
vim.keymap.set("n", "<F12>", function() require("dap").step_out() end)

vim.keymap.set("n", "<leader>b", function() require("dap").toggle_breakpoint() end)
vim.keymap.set("n", "<leader>du", function() require("dapui").toggle() end)
vim.keymap.set({ "n", "v" }, "<leader>de", function() require("dapui").eval() end)

vim.api.nvim_create_autocmd("BufNewFile", {
  pattern = { "page.tsx", "*/page.tsx" },
  group = vim.api.nvim_create_augroup("UserNextPageTemplate", { clear = true }),
  desc = "Insert Next.js page.tsx template",
  callback = function(args)
    local bufnr = args.buf
    local existing = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

    if #existing > 1 or (#existing == 1 and existing[1] ~= "") then return end

    local lines = {
      "const page = () => {",
      "  return (",
      "    <div>",
      "",
      "    </div>",
      "  )",
      "}",
      "",
      "export default page",
    }

    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 4, 4 })
  end,
})

-- === Regex utilities ===

vim.api.nvim_create_user_command("DeletePyDocstringsConfirm", function()
  vim.cmd [[%s/"""\_.\{-}"""//gc]]
  vim.cmd [[%s/'''\_.\{-}'''//gc]]
end, {
  desc = "Delete Python docstrings (with confirmation)",
})

vim.api.nvim_create_user_command("DeleteHashCommentsConfirm", function() vim.cmd [[%s/#.*//gc]] end, {
  desc = "Delete all # comments (with confirmation)",
})

vim.api.nvim_create_user_command("DeleteFullLineCommentsConfirm", function() vim.cmd [[%s/^\s*#.*//gc]] end, {
  desc = "Delete full-line comments only (with confirmation)",
})

vim.cmd "cabbrev dpd DeletePyDocstringsConfirm"
vim.cmd "cabbrev dpc DeleteHashCommentsConfirm"
vim.cmd "cabbrev dpfc DeleteFullLineCommentsConfirm"

local function smart_find_files() require("telescope.builtin").find_files() end

-- original key
vim.keymap.set("n", "<leader>ff", smart_find_files, { desc = "Find Files" })

-- new double leader key
vim.keymap.set("n", "<leader><leader>f", smart_find_files, { desc = "Find Files" })

require "configs.surround"

return function()
  vim.diagnostic.config {
    virtual_text = false,
    float = {
      border = "rounded",
      source = "always",
    },
  }

  vim.api.nvim_create_autocmd("CursorHold", {
    callback = function() vim.diagnostic.open_float(nil, { focusable = false }) end,
  })
end
