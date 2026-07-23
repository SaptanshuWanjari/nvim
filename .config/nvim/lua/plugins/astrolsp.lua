-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroLSP allows you to customize the features in AstroNvim's LSP configuration engine
-- Configuration documentation can be found with `:h astrolsp`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
local function apply_code_action(client, action, bufnr)
  if action.edit then vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding) end
  if not action.command then return end

  local command = type(action.command) == "table" and action.command
    or { command = action.command, arguments = action.arguments }
  client:exec_cmd(command, { bufnr = bufnr })
end

local run_source_actions

local function supports_command(client, command)
  if not client then return false end
  local provider = client.server_capabilities and client.server_capabilities.executeCommandProvider
  local commands = provider and provider.commands
  if type(commands) ~= "table" then return false end
  return vim.tbl_contains(commands, command)
end

local function add_missing_imports(bufnr, timeout_ms)
  bufnr = bufnr or 0
  local applied = run_source_actions(bufnr, { "source.addMissingImports.ts", "source.addMissingImports" }, timeout_ms)
  if applied then return true end

  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "vtsls" })[1]
  if not client then return false end

  local text_document = vim.lsp.util.make_text_document_params(bufnr)
  local file = text_document.uri
  local commands = { "typescript.addMissingImports", "_typescript.addMissingImports" }
  for _, command in ipairs(commands) do
    if not supports_command(client, command) then goto continue end
    local ok = pcall(client.exec_cmd, client, {
      command = command,
      arguments = { file },
    }, { bufnr = bufnr })
    if ok then return true end
    ::continue::
  end

  return false
end

run_source_actions = function(bufnr, kinds, timeout_ms)
  bufnr = bufnr or 0
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "vtsls" })[1]
  if not client then return false end

  local line_count = vim.api.nvim_buf_line_count(bufnr)
  local end_line = math.max(line_count - 1, 0)
  local end_col = #vim.api.nvim_buf_get_lines(bufnr, end_line, end_line + 1, false)[1]
  local params = vim.lsp.util.make_given_range_params({ 0, 0 }, { end_line, end_col }, bufnr, client.offset_encoding)
  params.context = {
    only = kinds,
    diagnostics = vim.diagnostic.get(bufnr),
  }

  local responses = vim.lsp.buf_request_sync(bufnr, "textDocument/codeAction", params, timeout_ms or 1500)
  if not responses then return false end

  local allowed = {}
  for _, kind in ipairs(kinds) do
    allowed[kind] = true
  end

  local applied = false
  for client_id, response in pairs(responses) do
    for _, action in ipairs(response.result or {}) do
      if allowed[action.kind] then
        local resolved = action
        if action.data and client:supports_method("codeAction/resolve", bufnr) then
          local resolved_response = vim.lsp.buf_request_sync(bufnr, "codeAction/resolve", action, timeout_ms or 1500)
          if resolved_response and resolved_response[client_id] and resolved_response[client_id].result then
            resolved = resolved_response[client_id].result
          end
        end
        apply_code_action(vim.lsp.get_client_by_id(client_id) or client, resolved, bufnr)
        applied = true
      end
    end
  end

  return applied
end

local function typescript_fix_all(bufnr)
  bufnr = bufnr or 0
  local has_warnings = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.WARN }) > 0
  local has_info_or_hint = #vim.diagnostic.get(bufnr, { severity = { min = vim.diagnostic.severity.INFO } }) > 0

  add_missing_imports(bufnr, 1500)
  if has_warnings then run_source_actions(bufnr, { "source.removeUnused.ts", "source.removeUnused" }, 1500) end
  if not has_info_or_hint then
    run_source_actions(bufnr, { "source.organizeImports.ts", "source.organizeImports" }, 1500)
  end
end

local nextjs_auto_import_exclude_patterns = {
  "**/.next/**",
  "**/dist/**",
  "**/build/**",
  "**/coverage/**",
  "**/node_modules/**",
}

return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    -- Configuration table of features provided by AstroLSP
    features = {
      codelens = true, -- enable/disable codelens refresh on start
      inlay_hints = false, -- enable/disable inlay hints on start
      semantic_tokens = true, -- enable/disable semantic token highlighting
    },
    -- customize lsp formatting options
    formatting = {
      -- control auto formatting on save
      format_on_save = {
        enabled = true, -- enable or disable format on save globally
        allow_filetypes = { -- enable format on save for specified filetypes only
          -- "go",
        },
        ignore_filetypes = { -- disable format on save for specified filetypes
          -- "python",
          "javascript",
          "typescript",
          "jsx",
          "tsx",
          "javascriptreact",
          "typescriptreact",
          "css",
          "html",
          "json",
          "yaml",
          "toml",
          "http",
          "rest",
          -- "markdown",
        },
      },
      disabled = { -- disable formatting capabilities for the listed language servers
        -- disable lua_ls formatting capability if you want to use StyLua to format your lua code
        -- "lua_ls",
      },
      timeout_ms = 1000, -- default format timeout
      -- filter = function(client) -- fully override the default formatting function
      --   return true
      -- end
    },
    -- enable servers that you already have installed without mason
    servers = {
      "basedpyright",
      "vtsls",
      -- "pyright"
    },
    -- customize language server configuration options passed to `lspconfig`
    ---@diagnostic disable: missing-fields
    config = {
      -- clangd = { capabilities = { offsetEncoding = "utf-8" } },
      basedpyright = {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "basic",
              autoImportCompletions = true, -- Enable project-aware auto-import suggestions
              autoSearchPaths = true, -- Auto-detect common project roots like `src`
              diagnosticSeverityOverrides = {
                reportUnusedImport = "information",
                reportUnusedFunction = "information",
                reportUnusedVariable = "information",
              },
              inlayHints = {
                variableTypes = false,
                callArgumentNames = true,
                functionReturnTypes = false,
              },
            },
          },
        },
      },
      vtsls = {
        settings = {
          javascript = {
            suggest = {
              autoImports = true,
              includeCompletionsForImportStatements = true,
            },
            preferences = {
              importModuleSpecifier = "non-relative",
              importModuleSpecifierEnding = "minimal",
              quoteStyle = "single",
              autoImportFileExcludePatterns = nextjs_auto_import_exclude_patterns,
            },
            updateImportsOnFileMove = { enabled = "always" },
          },
          typescript = {
            suggest = {
              autoImports = true,
              includeCompletionsForImportStatements = true,
            },
            preferences = {
              importModuleSpecifier = "non-relative",
              importModuleSpecifierEnding = "minimal",
              includePackageJsonAutoImports = "auto",
              quoteStyle = "single",
              autoImportFileExcludePatterns = nextjs_auto_import_exclude_patterns,
            },
            updateImportsOnFileMove = { enabled = "always" },
          },
          vtsls = {
            autoUseWorkspaceTsdk = true,
            enableMoveToFileCodeAction = true,
            experimental = {
              completion = {
                enableServerSideFuzzyMatch = true,
                entriesLimit = 200,
              },
            },
          },
        },
      },
    },
    -- customize how language servers are attached
    handlers = {
      -- a function without a key is simply the default handler, functions take two parameters, the server name and the configured options table for that server
      -- function(server, opts) require("lspconfig")[server].setup(opts) end

      -- the key is the server that is being setup with `lspconfig`
      -- rust_analyzer = false, -- setting a handler to false will disable the set up of that language server
      pyright = false, -- explicitly disable pyright to prevent conflicts with basedpyright
      tsserver = false, -- prefer vtsls for TS/JS
      ts_ls = false, -- avoid duplicate TypeScript language servers
    },
    -- Configure buffer local auto commands to add when attaching a language server
    autocmds = {
      -- first key is the `augroup` to add the auto commands to (:h augroup)
      lsp_codelens_refresh = {
        -- Optional condition to create/delete auto command group
        -- can either be a string of a client capability or a function of `fun(client, bufnr): boolean`
        -- condition will be resolved for each client on each execution and if it ever fails for all clients,
        -- the auto commands will be deleted for that buffer
        cond = "textDocument/codeLens",
        -- cond = function(client, bufnr) return client.name == "lua_ls" end,
        -- list of auto commands to set
        {
          -- events to trigger
          event = { "InsertLeave", "BufEnter" },
          -- the rest of the autocmd options (:h nvim_create_autocmd)
          desc = "Refresh codelens (buffer)",
          callback = function(args)
            if require("astrolsp").config.features.codelens then vim.lsp.codelens.refresh { bufnr = args.buf } end
          end,
        },
      },
    },
    -- mappings to be set up on attaching of a language server
    mappings = {
      n = {
        -- a `cond` key can provided as the string of a server capability to be required to attach, or a function with `client` and `bufnr` parameters from the `on_attach` that returns a boolean
        gD = {
          function() vim.lsp.buf.declaration() end,
          desc = "Declaration of current symbol",
          cond = "textDocument/declaration",
        },
        ["<Leader>uY"] = {
          function() require("astrolsp.toggles").buffer_semantic_tokens() end,
          desc = "Toggle LSP semantic highlight (buffer)",
          cond = function(client)
            return client:supports_method("textDocument/semanticTokens/full", bufnr) and vim.lsp.semantic_tokens ~= nil
          end,
        },
      },
    },
    -- A custom `on_attach` function to be run after the default `on_attach` function
    -- takes two parameters `client` and `bufnr`  (`:h lspconfig-setup`)
    on_attach = function(client, bufnr)
      -- Disable diagnostics publishing for certain clients to avoid duplicates
      if client.name ~= "vtsls" and (client.name == "eslint" or client.name == "ts_ls" or client.name == "tsserver") then
        client.server_capabilities.diagnosticProvider = false
      end

      -- this would disable semanticTokensProvider for all clients
      -- client.server_capabilities.semanticTokensProvider = nil
      if client.name == "vtsls" then
        if not vim.g._typescript_fix_all_command_created then
          vim.api.nvim_create_user_command("TypeScriptFixAll", function() typescript_fix_all(0) end, {
            desc = "TypeScript: add imports, remove unused, organize imports",
          })
          vim.api.nvim_create_user_command("TypeScriptAddMissingImports", function() add_missing_imports(0, 1200) end, {
            desc = "TypeScript: add missing imports",
          })
          vim.g._typescript_fix_all_command_created = true
        end

        local ft = vim.bo[bufnr].filetype
        if ft == "javascriptreact" or ft == "typescriptreact" then
          vim.keymap.set("n", "<leader>lM", function() add_missing_imports(bufnr, 1200) end, {
            buffer = bufnr,
            desc = "React: add missing imports",
          })
        end

        local group = vim.api.nvim_create_augroup("vtsls_auto_imports_" .. bufnr, { clear = true })
        vim.api.nvim_create_autocmd("BufWritePre", {
          group = group,
          buffer = bufnr,
          desc = "Auto add missing imports with vtsls",
          callback = function() add_missing_imports(bufnr, 1200) end,
        })
      end
    end,
  },
}
