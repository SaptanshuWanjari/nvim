-- lua/telescope/_extensions/command_palette.lua
-- Entry point for the custom command_palette Telescope extension.

local telescope = require("telescope")
local picker = require("telescope._extensions.command_palette.picker")

return telescope.register_extension({
	exports = {
		palette = picker.palette,
	},
})
