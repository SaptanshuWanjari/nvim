-- lua/telescope/_extensions/command_palette/commands.lua
-- Define all command palette categories and entries here.
-- Each entry is either:
--   { "Label", "vim command string" }   → runs with vim.cmd()
--   { "Label", lua_function }           → calls the function directly

local M = {}

local function run_telescope_extension(name, callback)
	local ok_telescope, telescope = pcall(require, "telescope")
	if not ok_telescope then
		vim.notify("Telescope is not available", vim.log.levels.ERROR)
		return
	end

	local ok_load = pcall(telescope.load_extension, name)
	if not ok_load then
		vim.notify(string.format("Telescope extension '%s' is not installed", name), vim.log.levels.WARN)
		return
	end

	callback(telescope.extensions[name])
end

M.entries = {
	{
		"File",
		{ "Find Files",        ":Telescope find_files" },
		{ "Recent Files",      ":Telescope oldfiles" },
		{ "File Browser",      ":Telescope file_browser" },
		{ "Grep (live)",       function() run_telescope_extension("live_grep_args", function(ext) ext.live_grep_args() end) end },
		{ "Grep Word",         ":Telescope grep_string" },
	},
	{
		"Git",
		{ "Status",            ":Telescope git_status" },
		{ "Commits (log)",     ":Telescope git_commits" },
		{ "Branch Commits",    ":Telescope git_bcommits" },
		{ "Branches",          ":Telescope git_branches" },
		{ "Stash",             ":Telescope git_stash" },
	},
	{
		"LSP",
		{ "Code Actions",      vim.lsp.buf.code_action },
		{ "References",        ":Telescope lsp_references" },
		{ "Definitions",       ":Telescope lsp_definitions" },
		{ "Document Symbols",  ":Telescope lsp_document_symbols" },
		{ "Workspace Symbols", ":Telescope lsp_workspace_symbols" },
		{ "Diagnostics",       ":Telescope diagnostics" },
	},
	{
		"Telescope",
		{ "Buffers",           ":Telescope buffers" },
		{ "Keymaps",           ":Telescope keymaps" },
		{ "Commands",          ":Telescope commands" },
		{ "Help Tags",         ":Telescope help_tags" },
		{ "Colorschemes",      function() require("nvchad.themes").open() end },
		{ "Notifications",     ":Telescope noice" },
		{ "Undo History",      ":Telescope undo" },
	},
	{
		"Editor",
		{ "Toggle Diagnostics", function()
				local v = vim.diagnostic.is_enabled()
				vim.diagnostic.enable(not v)
			end },
		{ "Format Buffer",     vim.lsp.buf.format },
		{ "Source Config",     ":source $MYVIMRC" },
		{ "Lazy (plugins)",    ":Lazy" },
		{ "Mason (LSP tools)", ":Mason" },
	},
}

return M
