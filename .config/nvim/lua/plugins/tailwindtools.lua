return {
    { "roobert/tailwindcss-colorizer-cmp.nvim", lazy = true },
    {
        "NvChad/nvim-colorizer.lua",
        ft = { "html", "css", "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "svelte", "astro" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        opts = {},
        config = function()
            local nvchadcolorizer = require("colorizer")
            local tailwindcolorizer = require("tailwindcss-colorizer-cmp")

            nvchadcolorizer.setup({
                user_default_options = {
                    tailwind = true,
                },
                filetypes = { "html", "css", "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "svelte", "astro"},
            })

            tailwindcolorizer.setup({
                color_square_width = 2,
            })

        end,
    },
}
