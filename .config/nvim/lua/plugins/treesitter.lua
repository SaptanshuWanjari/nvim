---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      local query = vim.treesitter.query
      local aliases = {
        ex = "elixir",
        pl = "perl",
        sh = "bash",
        uxn = "uxntal",
        ts = "typescript",
      }

      local function get_node(match, capture_id)
        local node = match[capture_id]
        if type(node) == "table" then return node[1] end
        return node
      end

      local function info_to_lang(info)
        local text = (info or ""):lower()
        local ft = vim.filetype.match { filename = "a." .. text }
        return ft or aliases[text] or text
      end

      query.add_directive("set-lang-from-info-string!", function(match, _, bufnr, pred, metadata)
        local node = get_node(match, pred[2])
        if not node then return end
        local info = vim.treesitter.get_node_text(node, bufnr)
        metadata["injection.language"] = info_to_lang(info)
      end, { force = true, all = false })

      query.add_directive("set-lang-from-mimetype!", function(match, _, bufnr, pred, metadata)
        local node = get_node(match, pred[2])
        if not node then return end
        local value = vim.treesitter.get_node_text(node, bufnr)
        local map = {
          importmap = "json",
          module = "javascript",
          ["application/ecmascript"] = "javascript",
          ["text/ecmascript"] = "javascript",
        }
        if map[value] then
          metadata["injection.language"] = map[value]
          return
        end
        local parts = vim.split(value, "/", { plain = true })
        metadata["injection.language"] = parts[#parts]
      end, { force = true, all = false })
    end,
    opts = function(_, opts)
      opts = opts or {}
      opts.sync_install = false
      opts.auto_install = true
      opts.ensure_installed = opts.ensure_installed or {}
      opts.highlight = opts.highlight or {}
      opts.highlight.disable = function(_, buf)
        return require("core.perf").is_large_buf(buf)
      end
      local parsers = {
        "lua",
        "vim",
        "vimdoc",
        "query",
        "markdown",
        "markdown_inline",
        "javascript",
        "typescript",
        "tsx",
        "html",
        "css",
        "diff",
      }

      local existing = {}
      for _, p in ipairs(opts.ensure_installed) do
        existing[p] = true
      end
      for _, p in ipairs(parsers) do
        if not existing[p] then table.insert(opts.ensure_installed, p) end
      end

      return opts
    end,
  },
}
