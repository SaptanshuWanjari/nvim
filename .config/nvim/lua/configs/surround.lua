local M = {}
local ns = vim.api.nvim_create_namespace "dynamic_surround"

local function replace_once(str, pattern, replacement)
  local replaced = false
  local result = str:gsub(pattern, function(...)
    if replaced then return nil end
    replaced = true
    if type(replacement) == "function" then return replacement(...) end
    return replacement
  end)
  return result, replaced
end

local function snippet_doc_to_template(lines)
  local template = type(lines) == "table" and table.concat(lines, "\n") or tostring(lines or "")
  if template == "" then return nil end

  local replaced
  template, replaced = replace_once(template, "%${1:[^}]*}", "%s")
  if not replaced then template, replaced = replace_once(template, "%$1", "%s") end
  if not replaced then template, replaced = replace_once(template, "%${0:[^}]*}", "%s") end
  if not replaced then template, replaced = replace_once(template, "%$0", "%s") end

  template = template:gsub("%${%d+:([^}]*)}", "%1")
  template = template:gsub("%$%d+", "")

  if template:find "%%s" then return template end
  return template .. "(%s)"
end

local function normalize_snippet_input(input)
  return vim.trim(input:gsub("%$%b{}", ""):gsub("%$%d+", ""):gsub("%%s", ""):gsub("%z", ""))
end

local function get_luasnip_snippets(ft)
  local ok, ls = pcall(require, "luasnip")
  if not ok then return {} end

  local fts = { ft }
  local ok_util, util = pcall(require, "luasnip.util.util")
  if ok_util and ft ~= "" then fts = util.redirect_filetypes { ft } end

  local results = {}
  local seen = {}
  local snippets = {}
  for _, snippet_ft in ipairs(fts) do
    vim.list_extend(snippets, ls.get_snippets(snippet_ft) or {})
  end
  vim.list_extend(snippets, ls.get_snippets "all" or {})

  for _, snip in ipairs(snippets) do
    local trigger = snip.trigger
    if trigger and not seen[trigger] then
      seen[trigger] = true
      local doc = type(snip.get_docstring) == "function" and snip:get_docstring() or {}
      local insert = snippet_doc_to_template(doc)
      if insert then
        table.insert(results, {
          label = snip.name or trigger,
          trigger = trigger,
          insert = insert,
          description = snip.dscr or snip.description or "",
        })
      end
    end
  end
  return results
end

local function get_surround_entries(ft)
  local entries = {}
  for _, snip in ipairs(get_luasnip_snippets(ft)) do
    table.insert(entries, {
      label = snip.label,
      trigger = snip.trigger,
      insert = snip.insert,
      description = snip.description,
    })
  end
  return entries
end

-- Store the visual selection before opening the prompt
local saved_selection = {}

local function normalize_marks(start_pos, end_pos)
  local s = { unpack(start_pos) }
  local e = { unpack(end_pos) }

  if s[2] > e[2] or (s[2] == e[2] and s[3] > e[3]) then
    s, e = e, s
  end

  return s, e
end

local function clamp(value, min, max)
  if value < min then return min end
  if value > max then return max end
  return value
end

local function mark_range_for_set_text(buf, start_pos, end_pos)
  local s, e = normalize_marks(start_pos, end_pos)
  local line_count = vim.api.nvim_buf_line_count(buf)

  local start_row = clamp(s[2] - 1, 0, line_count - 1)
  local end_row = clamp(e[2] - 1, 0, line_count - 1)
  local start_line = vim.api.nvim_buf_get_lines(buf, start_row, start_row + 1, false)[1] or ""
  local end_line = vim.api.nvim_buf_get_lines(buf, end_row, end_row + 1, false)[1] or ""
  local start_col = clamp(s[3] - 1, 0, #start_line)
  local end_col = clamp(e[3], 0, #end_line)

  if start_row > end_row or (start_row == end_row and start_col > end_col) then
    start_row, end_row = end_row, start_row
    start_col, end_col = end_col, start_col
  end

  return start_row, start_col, end_row, end_col
end

local function get_visual_selection(buf, start_row, start_col, end_row, end_col)
  local lines = vim.api.nvim_buf_get_text(buf, start_row, start_col, end_row, end_col, {})

  if #lines == 0 then return "" end
  return table.concat(lines, "\n")
end

local function get_current_visual_range()
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    if vim.fn.exists "*getregionpos" == 1 then
      local ok, region = pcall(vim.fn.getregionpos, vim.fn.getpos "v", vim.fn.getpos ".", { type = mode })
      if ok and region and region[1] then
        local first = region[1][1]
        local last = region[#region][2]
        return normalize_marks({ 0, first[2], first[3], first[4] }, { 0, last[2], last[3], last[4] })
      end
    end

    return normalize_marks(vim.fn.getpos "v", vim.fn.getpos ".")
  end

  return normalize_marks(vim.fn.getpos "'<", vim.fn.getpos "'>")
end

local expression_nodes = {
  array_access = true,
  assignment_expression = true,
  binary_expression = true,
  character_literal = true,
  call_expression = true,
  decimal_integer_literal = true,
  field_access = true,
  floating_point_literal = true,
  function_call = true,
  identifier = true,
  integer_literal = true,
  literal = true,
  method_invocation = true,
  object_creation_expression = true,
  parenthesized_expression = true,
  scoped_identifier = true,
  string_fragment = true,
  string_literal = true,
  unary_expression = true,
}

local stop_nodes = {
  block = true,
  class_body = true,
  declaration = true,
  expression_statement = true,
  for_statement = true,
  if_statement = true,
  line_comment = true,
  local_variable_declaration = true,
  method_declaration = true,
  program = true,
  return_statement = true,
  statement_block = true,
  while_statement = true,
}

local function get_node_range(node)
  local start_row, start_col, end_row, end_col = node:range()
  return { 0, start_row + 1, start_col + 1, 0 }, { 0, end_row + 1, end_col, 0 }
end

local function get_expression_range()
  local ok, node = pcall(vim.treesitter.get_node)
  if not ok or not node then return nil end

  local candidate = expression_nodes[node:type()] and node or nil
  local parent = node:parent()
  while parent do
    local node_type = parent:type()
    if stop_nodes[node_type] then break end
    if expression_nodes[node_type] then candidate = parent end
    parent = parent:parent()
  end

  if candidate then return get_node_range(candidate) end
end

local function get_word_range()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local start_col = col + 1
  local end_col = col

  while start_col > 1 and line:sub(start_col - 1, start_col - 1):match "[%w_%.%(%)]" do
    start_col = start_col - 1
  end
  while end_col < #line and line:sub(end_col + 1, end_col + 1):match "[%w_%.%(%)]" do
    end_col = end_col + 1
  end

  if start_col <= end_col then return { 0, row, start_col, 0 }, { 0, row, end_col, 0 } end
end

local function apply_surround(template_str, selection)
  template_str = normalize_snippet_input(template_str)
  local replacement = selection:gsub("%%", "%%%%")
  if template_str:find "%%s" then
    return (template_str:gsub("%%s", replacement, 1))
  elseif template_str:find "%(%s*\"\"%s*%)" then
    return (template_str:gsub("%(%s*\"\"%s*%)", "(" .. replacement .. ")", 1))
  elseif template_str:find "%(%s*''%s*%)" then
    return (template_str:gsub("%(%s*''%s*%)", "(" .. replacement .. ")", 1))
  elseif template_str:find "%(%s*%)" then
    return (template_str:gsub("%(%s*%)", "(" .. replacement .. ")", 1))
  else
    return template_str .. "(" .. selection .. ")"
  end
end

-- Replace visual selection in buffer with surrounded text
local function replace_selection(new_text)
  local buf = saved_selection.buf
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then return end

  local start_pos = vim.api.nvim_buf_get_extmark_by_id(buf, ns, saved_selection.start_mark, {})
  local end_pos = vim.api.nvim_buf_get_extmark_by_id(buf, ns, saved_selection.end_mark, {})
  if #start_pos == 0 or #end_pos == 0 then return end

  local replacement = vim.split(new_text, "\n", { plain = true })
  local start_row, start_col = start_pos[1], start_pos[2]
  local end_row, end_col = end_pos[1], end_pos[2]
  vim.api.nvim_buf_set_text(buf, start_row, start_col, end_row, end_col, replacement)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
end

-- Floating input window with completion
function M.surround_prompt()
  local source_buf = vim.api.nvim_get_current_buf()
  local source_ft = vim.bo.filetype
  local start_pos, end_pos
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    start_pos, end_pos = get_current_visual_range()
  else
    start_pos, end_pos = get_expression_range()
    if not start_pos then start_pos, end_pos = get_word_range() end
    if not start_pos then return end
  end
  local start_row, start_col, end_row, end_col = mark_range_for_set_text(source_buf, start_pos, end_pos)
  local selected_text = get_visual_selection(source_buf, start_row, start_col, end_row, end_col)
  vim.api.nvim_buf_clear_namespace(source_buf, ns, 0, -1)
  local start_mark = vim.api.nvim_buf_set_extmark(source_buf, ns, start_row, start_col, {
    right_gravity = false,
  })
  local end_mark = vim.api.nvim_buf_set_extmark(source_buf, ns, end_row, end_col, {
    right_gravity = true,
  })

  saved_selection = {
    buf = source_buf,
    start_mark = start_mark,
    end_mark = end_mark,
    text = selected_text,
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = source_ft
  vim.b[buf]._surround_prompt = true
  vim.b[buf].completion = true
  vim.g._surround_source_ft = source_ft
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "" })

  local clients = vim.lsp.get_clients and vim.lsp.get_clients { bufnr = source_buf }
    or vim.lsp.get_active_clients { bufnr = source_buf }
  for _, client in ipairs(clients or {}) do
    pcall(vim.lsp.buf_attach_client, buf, client.id)
  end

  local width = 50
  local height = 1
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "cursor",
    width = width,
    height = height,
    col = 0,
    row = 1,
    style = "minimal",
    border = "rounded",
    title = " Surround with ",
    title_pos = "center",
  })

  vim.wo[win].winhl = "Normal:NormalFloat,FloatBorder:FloatBorder"

  vim.cmd "startinsert"

  vim.schedule(function()
    local ok, blink = pcall(require, "blink.cmp")
    if ok and vim.api.nvim_get_current_buf() == buf then blink.show() end
  end)

  
  local submit = function()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local input = normalize_snippet_input(table.concat(lines, "\n"))
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    if input == "" then return end

    for _, entry in ipairs(get_surround_entries(vim.g._surround_source_ft or "")) do
      if entry.label == input or entry.trigger == input or entry.insert == input then
        replace_selection(apply_surround(entry.insert, saved_selection.text))
        return
      end
    end

    replace_selection(apply_surround(input, saved_selection.text))
  end

  local close = function()
    vim.api.nvim_buf_clear_namespace(source_buf, ns, 0, -1)
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end

  vim.keymap.set({ "i", "n" }, "<CR>", submit, { buffer = buf, nowait = true })
  vim.keymap.set({ "i", "n" }, "<Esc>", close, { buffer = buf, nowait = true })
end

M.get_surround_entries = get_surround_entries
M.get_luasnip_surround_snippets = get_luasnip_snippets

vim.keymap.set({ "n", "v" }, "<leader>o", function()
  require("configs.surround").surround_prompt()
end, { desc = "Dynamic surround with completion" })

return M
