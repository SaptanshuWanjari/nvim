-- Automatically append semicolons or colons based on the filetype context when pressing Enter.
local M = {}

M.smart_enter = function()
    local ft = vim.bo.filetype
    local line = vim.api.nvim_get_current_line()
    local col = vim.fn.col('.') - 1
    
    -- Only do this if cursor is at the end of the line (or only whitespace follows)
    local after_cursor = line:sub(col + 1)
    if after_cursor:match("%S") then
        return "<CR>"
    end

    local text = line:sub(1, col)
    local trimmed = vim.trim(text)

    -- If line is empty, just insert a newline
    if trimmed == "" then return "<CR>" end

    if ft == "python" then
        -- Python: append ':' for keywords that start a block
        if trimmed:match("^def ") or 
           trimmed:match("^class ") or 
           trimmed:match("^if ") or 
           trimmed:match("^elif ") or 
           trimmed:match("^else$") or 
           trimmed:match("^for ") or 
           trimmed:match("^while ") or 
           trimmed:match("^try$") or 
           trimmed:match("^except ") or 
           trimmed:match("^except$") or 
           trimmed:match("^finally$") or 
           trimmed:match("^with ") or
           trimmed:match("^match ") or
           trimmed:match("^case ") then
            -- if missing colon, append it
            if not trimmed:match(":$") then
                return ":<CR>"
            end
        end

    elseif vim.tbl_contains({ "javascript", "typescript", "java", "c", "cpp", "javascriptreact", "typescriptreact", "css", "go" }, ft) then
        local last_char = trimmed:sub(-1)
        
        -- Ignore characters where a semicolon is absolutely structurally invalid to append right now
        local no_semi_chars = { 
            ["{"] = true, ["}"] = true, [","] = true, 
            [";"] = true, [":"] = true, ["("] = true, 
            ["["] = true, ["="] = true, ["+"] = true, 
            ["-"] = true, ["*"] = true, ["/"] = true, 
            ["|"] = true, ["&"] = true, ["<"] = true, 
            [">"] = true, ["!"] = true, ["?"] = true 
        }

        if last_char == "" or no_semi_chars[last_char] then
            return "<CR>"
        end

        if ft == "css" then
            return ";<CR>"
        end

        -- Treesitter AST validation
        local has_ts, _ = pcall(require, "nvim-treesitter")
        if has_ts then
            local curr_buf = vim.api.nvim_get_current_buf()
            local ok_parser, parser = pcall(vim.treesitter.get_parser, curr_buf, ft)
            if ok_parser and parser then
                parser:parse()
                local node = vim.treesitter.get_node()
                local curr = node
                
                local require_semi = false
                local forbid_semi = false

                -- Traverse the AST upwards from the cursor to determine the context
                while curr do
                    local node_type = curr:type()
                    
                    if node_type == "comment" or node_type == "string" or node_type == "template_string" then
                        return "<CR>" -- Never modify inside string/comments
                    end

                    -- Check structures that explicitly forbid semicolons at the line end
                    if node_type == "class_declaration" or 
                       node_type == "interface_declaration" or 
                       node_type == "enum_declaration" or
                       node_type == "try_statement" or
                       node_type == "catch_clause" or
                       node_type == "finally_clause" or
                       node_type == "annotation" or
                       node_type == "decorator" or
                       node_type == "if_statement" or
                       node_type == "while_statement" or
                       node_type == "for_statement" or
                       node_type == "preproc_def" or
                       node_type == "preproc_function_def" or
                       node_type == "function_definition" or
                       node_type == "switch_statement" then
                        
                        -- Exception: if we are inside the init part of a for-loop, it's an expression statement, so we can add ;
                        if curr ~= node and node:type() == "expression_statement" then
                            require_semi = true
                        else
                            forbid_semi = true
                        end
                    end

                    -- Check method declarations (forbid unless inside interface or abstract)
                    if node_type == "method_declaration" then
                        forbid_semi = true
                        -- Traverse to see if it's inside an interface or has abstract modifier
                        local p = curr:parent()
                        while p do
                            if p:type() == "interface_declaration" or p:type() == "annotation_type_declaration" then
                                forbid_semi = false
                                require_semi = true
                                break
                            end
                            p = p:parent()
                        end
                        
                        -- Check for abstract modifier locally in Java
                        for i = 0, curr:child_count() - 1 do
                            local child = curr:child(i)
                            if child:type() == "modifiers" then
                                for j = 0, child:child_count() - 1 do
                                    if child:child(j):type() == "abstract" then
                                        forbid_semi = false
                                        require_semi = true
                                        break
                                    end
                                end
                            end
                        end
                    end

                    -- Check standard statement types that heavily require semicolons
                    if node_type == "expression_statement" or
                       node_type == "local_variable_declaration" or
                       node_type == "field_declaration" or
                       node_type == "return_statement" or
                       node_type == "throw_statement" or
                       node_type == "break_statement" or
                       node_type == "continue_statement" or
                       node_type == "import_declaration" or
                       node_type == "package_declaration" or
                       node_type == "export_statement" or
                       node_type == "type_alias_declaration" or
                       node_type == "variable_declaration" or
                       node_type == "declaration" then
                        
                        require_semi = true
                    end
                    
                    curr = curr:parent()
                end

                if forbid_semi and not require_semi then
                    return "<CR>"
                end
                if require_semi then
                    return ";<CR>"
                end
            end
        end

        -- Fallback heuristics if Treesitter fails or is inconclusive
        if trimmed:match("^if%s*%(") or trimmed:match("^for%s*%(") or trimmed:match("^while%s*%(") or trimmed:match("^switch%s*%(") or trimmed:match("^catch%s*%(") then
            if last_char == ")" then
                return "<CR>"
            end
        end
        
        if ft == "java" and trimmed:match("^@") then return "<CR>" end
        if (ft == "c" or ft == "cpp") and trimmed:match("^#") then return "<CR>" end
        if trimmed:match("^//") or trimmed:match("^/%*") or trimmed:match("^%*") then return "<CR>" end
        
        -- Blocks without braces false positive mitigation (e.g. `else`, `try`) in fallback
        if trimmed:match("^else$") or trimmed:match("^try$") or trimmed:match("^finally$") or trimmed:match("^do$") then return "<CR>" end

        return ";<CR>"
    end

    -- Default fallback
    return "<CR>"
end


-- Variant called by <leader><CR>: evaluates the FULL line (cursor may be anywhere)
-- because <Esc>A will have moved cursor to end-of-line before inserting.
M.smart_enter_eol = function()
    local ft = vim.bo.filetype
    local line = vim.api.nvim_get_current_line()
    local trimmed = vim.trim(line)

    if trimmed == "" then return "<Esc>A<CR>" end

    -- Already has a semicolon / colon at end – just open a new line
    if trimmed:sub(-1) == ";" or trimmed:sub(-1) == "{" or trimmed:sub(-1) == "}" then
        return "<Esc>A<CR>"
    end

    if ft == "python" then
        if trimmed:match("^def ") or
           trimmed:match("^class ") or
           trimmed:match("^if ") or
           trimmed:match("^elif ") or
           trimmed:match("^else$") or
           trimmed:match("^for ") or
           trimmed:match("^while ") or
           trimmed:match("^try$") or
           trimmed:match("^except") or
           trimmed:match("^finally$") or
           trimmed:match("^with ") or
           trimmed:match("^match ") or
           trimmed:match("^case ") then
            if not trimmed:match(":$") then
                return "<Esc>A:<CR>"
            end
        end
        return "<Esc>A<CR>"
    end

    if vim.tbl_contains({ "javascript", "typescript", "java", "c", "cpp", "javascriptreact", "typescriptreact", "css", "go" }, ft) then
        local last_char = trimmed:sub(-1)
        local no_semi_chars = {
            ["{"] = true, ["}"] = true, [","] = true,
            [";"] = true, [":"] = true, ["("] = true,
            ["["] = true, ["="] = true, ["+"] = true,
            ["-"] = true, ["*"] = true, ["/"] = true,
            ["|"] = true, ["&"] = true, ["<"] = true,
            [">"] = true, ["!"] = true, ["?"] = true
        }

        if no_semi_chars[last_char] then return "<Esc>A<CR>" end

        if ft == "css" then return "<Esc>A;<CR>" end

        -- Treesitter AST validation (cursor is in-buffer so we can query directly)
        local has_ts, _ = pcall(require, "nvim-treesitter")
        if has_ts then
            local curr_buf = vim.api.nvim_get_current_buf()
            local ok_parser, parser = pcall(vim.treesitter.get_parser, curr_buf, ft)
            if ok_parser and parser then
                parser:parse()
                -- Evaluate at end-of-line position
                local row = vim.api.nvim_win_get_cursor(0)[1] - 1
                local eol_col = math.max(0, #line - 1)
                local ok_node, node = pcall(vim.treesitter.get_node, { pos = { row, eol_col } })
                if ok_node and node then
                    local curr = node
                    local require_semi = false
                    local forbid_semi = false

                    while curr do
                        local nt = curr:type()
                        if nt == "comment" or nt == "string" or nt == "template_string" then
                            return "<Esc>A<CR>"
                        end
                        if nt == "class_declaration" or nt == "interface_declaration" or
                           nt == "enum_declaration" or nt == "try_statement" or
                           nt == "catch_clause" or nt == "finally_clause" or
                           nt == "annotation" or nt == "decorator" or
                           nt == "if_statement" or nt == "while_statement" or
                           nt == "for_statement" or nt == "preproc_def" or
                           nt == "preproc_function_def" or nt == "function_definition" or
                           nt == "switch_statement" then
                            if curr ~= node and node:type() == "expression_statement" then
                                require_semi = true
                            else
                                forbid_semi = true
                            end
                        end
                        if nt == "method_declaration" then
                            forbid_semi = true
                            local p = curr:parent()
                            while p do
                                if p:type() == "interface_declaration" or p:type() == "annotation_type_declaration" then
                                    forbid_semi = false; require_semi = true; break
                                end
                                p = p:parent()
                            end
                        end
                        if nt == "expression_statement" or nt == "local_variable_declaration" or
                           nt == "field_declaration" or nt == "return_statement" or
                           nt == "throw_statement" or nt == "break_statement" or
                           nt == "continue_statement" or nt == "import_declaration" or
                           nt == "package_declaration" or nt == "export_statement" or
                           nt == "type_alias_declaration" or nt == "variable_declaration" or
                           nt == "declaration" then
                            require_semi = true
                        end
                        curr = curr:parent()
                    end

                    if forbid_semi and not require_semi then return "<Esc>A<CR>" end
                    if require_semi then return "<Esc>A;<CR>" end
                end
            end
        end

        -- Fallback heuristics
        if ft == "java" and trimmed:match("^@") then return "<Esc>A<CR>" end
        if (ft == "c" or ft == "cpp") and trimmed:match("^#") then return "<Esc>A<CR>" end
        if trimmed:match("^//") or trimmed:match("^/%*") or trimmed:match("^%*") then return "<Esc>A<CR>" end
        if trimmed:match("^else$") or trimmed:match("^try$") or trimmed:match("^finally$") or trimmed:match("^do$") then return "<Esc>A<CR>" end

        return "<Esc>A;<CR>"
    end

    return "<Esc>A<CR>"
end

return M
