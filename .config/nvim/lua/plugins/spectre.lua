return {
	"nvim-pack/nvim-spectre",
	cmd = "Spectre",
	dependencies = { "nvim-lua/plenary.nvim" },
	config = function()
		local spectre = require("spectre")
		spectre.setup({
			default = {
				find = {
					-- ignore case
					-- cmd = "vi -c 'set ic' -c '/' -c 'nohl' -c 'redraw'",
				},
				replace = {
					-- cmd = "vi -c 'set relnumber' -c '%s/{find}/{replace}/gc' -c 'nohl' -c 'redraw'",
				},
			},
			-- style = "dropdown",
			-- is_insert_mode = false,
		})

		vim.keymap.set("n", "<leader>sP", function()
			spectre.open()
		end, { desc = "Spectre (search & replace in project)" })

		vim.keymap.set("n", "<leader>sf", function()
			spectre.open_file_search()
		end, { desc = "Spectre search in current file" })
	end,
}
