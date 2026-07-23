return {
	"m4xshen/hardtime.nvim",
	enabled = true,
	dependencies = { "MunifTanjim/nui.nvim" },
	-- Was told to use this event by m4xshen himself, in discord
	-- https://discord.com/channels/1323810827220029441/1371572869838012487/1371660878344097832
	event = "VeryLazy",
	keys = {
		-- { "j", "v:count == 0 ? 'gj' : 'j'", mode = { "n", "x" }, expr = true, silent = true, desc = "Down" },
		-- { "k", "v:count == 0 ? 'gk' : 'k'", mode = { "n", "x" }, expr = true, silent = true, desc = "Up" },
	},
	opts = function(_, opts)
		opts.restricted_keys = opts.restricted_keys or {}
		opts.disabled_keys = opts.disabled_keys or {}

		opts.restricted_keys["gj"] = false
		opts.restricted_keys["gk"] = false
		opts.restricted_keys["h"] = false
		opts.restricted_keys["j"] = false
		opts.restricted_keys["k"] = false
		opts.restricted_keys["l"] = false
		opts.restricted_keys["<Up>"] = false
		opts.restricted_keys["<Down>"] = false
		opts.restricted_keys["<Left>"] = false
		opts.restricted_keys["<Right>"] = false

		opts.disabled_keys["<Up>"] = false
		opts.disabled_keys["<Down>"] = false
		opts.disabled_keys["<Left>"] = false
		opts.disabled_keys["<Right>"] = false
    opts.disable_mouse=false
		opts.max_count = 12
	end,
}
