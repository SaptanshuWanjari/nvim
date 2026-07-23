-- lua/telescope/_extensions/command_palette/picker.lua
-- Core Telescope picker logic for the command palette.

local pickers  = require("telescope.pickers")
local finders  = require("telescope.finders")
local themes   = require("telescope.themes")
local conf     = require("telescope.config").values
local actions  = require("telescope.actions")
local state    = require("telescope.actions.state")
local commands = require("telescope._extensions.command_palette.commands")

local M = {}

-- Flatten categorized entries into a list of { display, category, action } rows.
local function build_entries()
	local flat = {}
	for _, category in ipairs(commands.entries) do
		local cat_name = category[1]
		for i = 2, #category do
			local item = category[i]
			table.insert(flat, {
				display  = string.format("%-12s  %s", "[" .. cat_name .. "]", item[1]),
				category = cat_name,
				label    = item[1],
				action   = item[2],
			})
		end
	end
	return flat
end

-- Execute an action: vim command string or Lua function.
local function run(action)
	if type(action) == "function" then
		action()
	elseif type(action) == "string" then
		-- Strip leading colon so vim.cmd works with or without it.
		local cmd = action:match("^:(.+)$") or action
		vim.cmd(cmd)
	end
end

function M.palette(opts)
	opts = themes.get_dropdown(vim.tbl_extend("force", {
		prompt_title = " Command Palette",
		previewer    = false,
		layout_config = { width = 0.55, height = 0.6 },
	}, opts or {}))

	local entries = build_entries()

	pickers.new(opts, {
		finder = finders.new_table({
			results = entries,
			entry_maker = function(entry)
				return {
					value   = entry,
					display = entry.display,
					ordinal = entry.category .. " " .. entry.label,
				}
			end,
		}),
		sorter = conf.generic_sorter(opts),
		attach_mappings = function(prompt_bufnr)
			actions.select_default:replace(function()
				actions.close(prompt_bufnr)
				local sel = state.get_selected_entry()
				if sel then
					run(sel.value.action)
				end
			end)
			return true
		end,
	}):find()
end

return M
