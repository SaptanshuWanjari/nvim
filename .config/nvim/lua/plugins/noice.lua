-- active override for AstroCommunity noice config

local function open_noice_history_ivy()
    local ok_telescope, telescope = pcall(require, "telescope")
    if ok_telescope and pcall(telescope.load_extension, "noice") then
        local ok_themes, themes = pcall(require, "telescope.themes")
        local opts = ok_themes and themes.get_ivy() or {}
        telescope.extensions.noice.noice(opts)
        return
    end
    require("noice").cmd("history")
end

return {
    {
        "folke/noice.nvim",
        event = "UIEnter",
        dependencies = {
            "MunifTanjim/nui.nvim",
            {
                "rcarriga/nvim-notify",
                opts = {
                    stages = "fade",
                    timeout = 2500,
                    top_down = true,
                    background_colour = "#000000",
                    render = "wrapped-compact",
                },
            },
        },
        opts = {
            -- ── Cmdline ──────────────────────────────────────────────────────────
            cmdline = {
                enabled = true,
                view = "cmdline_popup", -- floating centered popup (not bottom bar)
                opts = {},
                ---@type table<string, CmdlineFormat>
                format = {
                    cmdline = { pattern = "^:", icon = "", lang = "vim" },
                    search_down = { kind = "search", pattern = "^/", icon = "  ", lang = "regex" },
                    search_up = { kind = "search", pattern = "^%?", icon = "  ", lang = "regex" },
                    filter = { pattern = "^:%s*!", icon = "$", lang = "bash" },
                    lua = { pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" }, icon = "", lang = "lua" },
                    help = { pattern = "^:%s*he?l?p?%s+", icon = "󰋗" },
                    input = { view = "cmdline_input", icon = "󰥻 " },
                },
            },

            -- ── Messages ─────────────────────────────────────────────────────────
            messages = {
                enabled = true,
                view = "notify",
                view_error = "notify",
                view_warn = "notify",
                view_history = "messages",
                view_search = "virtualtext",
            },

			-- ── Popupmenu (native cmdline completions) ───────────────────────────
			-- Use blink.cmp for completions (it integrates with native cmdline)
			popupmenu = {
				enabled = true,
				---@type 'nui'|'cmp'
				backend = "nui",
			},

            -- ── LSP ───────────────────────────────────────────────────────────────
            lsp = {
                override = {
                    -- Let noice render LSP hover / signature docs with Treesitter markdown
                    ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                    ["vim.lsp.util.stylize_markdown"] = true,
                    -- Render nvim-cmp documentation items with Treesitter (Handled by blink now)
                    ["cmp.entry.get_documentation"] = false,
                },
                hover = { enabled = true },
                -- Disable auto signature popup in insert mode to avoid focus interruptions.
                -- You can still trigger signature help manually via keymap below.
                signature = { enabled = false },
                progress = { enabled = false },
                message = { enabled = true, view = "notify" },
                documentation = {
                    view = "hover",
                    opts = {
                        lang = "markdown",
                        replace = true,
                        render = "plain",
                        format = { "{message}" },
                        win_options = { concealcursor = "n", conceallevel = 3 },
                    },
                },
            },

            notify = {
                enabled = true,
                view = "notify",
            },

            -- ── Presets ─────────────────────────────────────────────────────────
            presets = {
                bottom_search = false, -- keep search in the centered popup too
                command_palette = true, -- ENABLED: provides a VS Code-like command palette
                long_message_to_split = false,
                inc_rename = true,
                lsp_doc_border = true, -- add border to hover/signature windows
            },

            -- ── View customisation ────────────────────────────────────────────────
            views = {
                cmdline_popup = {
                    position = {
                        row = "38%", -- slightly above center
                        col = "50%",
                    },
                    size = {
                        min_width = 50,
                        width = "auto",
                        height = "auto",
                    },
                    border = {
                        style = "rounded",
                        padding = { 0, 1 },
                    },
                    win_options = {
                        winblend = 5, -- match working nvim config to avoid heavy black fill
                        winhighlight = {
                            Normal = "Normal", -- use editor Normal, not NormalFloat
                            FloatBorder = "DiagnosticInfo", -- subtle border colour
                        },
                    },
                },
                -- The completion menu that appears below the cmdline_popup
                cmdline_popupmenu = {
                    relative = "editor",
                    position = {
                        row = "55%",
                        col = "50%",
                    },
                    size = {
                        width = 50,
                        height = "auto",
                        max_height = 12,
                    },
                    border = {
                        style = "rounded",
                        padding = { 0, 1 },
                    },
                    win_options = {
                        winblend = 5,
                        winhighlight = {
                            Normal = "Normal",
                            FloatBorder = "DiagnosticInfo",
                        },
                    },
                },
                cmdline_input = {
                    position = {
                        row = "38%",
                        col = "50%",
                    },
                    size = {
                        width = 60,
                        height = "auto",
                    },
                    border = {
                        style = "rounded",
                        padding = { 0, 1 },
                    },
                    win_options = {
                        winblend = 5,
                        winhighlight = {
                            Normal = "Normal",
                            FloatBorder = "DiagnosticInfo",
                        },
                    },
                },
            },

            -- ── Routes ──────────────────────────────────────────────────────────
            routes = {
                -- Skip "written" messages (e.g. "1 line, 32 bytes written")
                {
                    filter = { event = "msg_show", kind = "", find = "written" },
                    opts = { skip = true },
                },
                -- Silence noisy ESLint RPC failures globally.
                {
                    filter = { event = "notify", find = "eslint: -32603: Request textDocument/diagnostic failed" },
                    opts = { skip = true },
                },
                {
                    filter = { event = "notify", find = "Converting circular structure to JSON" },
                    opts = { skip = true },
                },
                -- Skip search-count virtual text noise
                {
                    filter = { event = "msg_show", kind = "search_count" },
                    opts = { skip = true },
                },
                -- Route hard errors to notify so they don't fill the cmdline area.
                {
                    filter = { event = "msg_show", kind = "emsg" },
                    view = "notify",
                },
            },
        },

        -- ── Keymaps ──────────────────────────────────────────────────────────────
        keys = {
            {
                "<leader>snl",
                function()
                    require("noice").cmd("last")
                end,
                desc = "Noice: Last Message",
            },
            {
                "<leader>snh",
                function()
                    open_noice_history_ivy()
                end,
                desc = "Noice: Message History",
            },
            {
                "<leader>sna",
                function()
                    require("noice").cmd("all")
                end,
                desc = "Noice: All",
            },
            {
                "<leader>snd",
                function()
                    require("noice").cmd("dismiss")
                end,
                desc = "Noice: Dismiss All",
            },
            {
                "<leader>lS",
                function()
                    vim.lsp.buf.signature_help()
                end,
                desc = "LSP: Signature Help",
            },
            -- Scroll noice hover/lsp docs from normal mode
            {
                "<c-f>",
                function()
                    if not require("noice.lsp").scroll(4) then
                        return "<c-f>"
                    end
                end,
                silent = true,
                expr = true,
                mode = { "i", "n", "s" },
                desc = "Scroll Noice docs forward",
            },
            {
                "<c-b>",
                function()
                    if not require("noice.lsp").scroll(-4) then
                        return "<c-b>"
                    end
                end,
                silent = true,
                expr = true,
                mode = { "i", "n", "s" },
                desc = "Scroll Noice docs backward",
            },
        },
    },
}
