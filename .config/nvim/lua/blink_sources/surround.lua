local surround = require "configs.surround"

local M = {}

function M.new() return setmetatable({}, { __index = M }) end

function M:enabled() return vim.b._surround_prompt == true end

function M:get_completions(ctx, callback)
  local items = {}

  local ft = vim.g._surround_source_ft or ""
  for _, s in ipairs(surround.get_surround_entries(ft)) do
    local description = s.description
    if type(description) == "table" then description = table.concat(description, "\n") end

    table.insert(items, {
      label = s.label,
      filterText = table.concat({ s.label, s.trigger, s.insert }, " "),
      insertText = s.trigger,
      kind = 15,
      documentation = description ~= "" and {
        kind = "markdown",
        value = string.format("**Trigger:** `%s`\n\n```%s\n%s\n```", s.trigger, ft, s.insert),
      } or nil,
    })
  end

  callback { items = items, is_incomplete_forward = false, is_incomplete_backward = false }
end

return M
