-- plugins/base46.lua
return {
  {
    "notken12/base46-colors",
    lazy = false,
    priority = 1000,
    config = function()
      local state_file = vim.fn.stdpath "state" .. "/last_colorscheme"
      local fallback = "onedark"

      local function apply_colorscheme(name)
        local ok = pcall(vim.cmd.colorscheme, name)
        return ok
      end

      local function load_saved_colorscheme()
        if vim.fn.filereadable(state_file) ~= 1 then
          apply_colorscheme(fallback)
          return
        end
        local lines = vim.fn.readfile(state_file)
        local saved = lines and lines[1] or nil
        if saved and saved ~= "" and apply_colorscheme(saved) then return end
        apply_colorscheme(fallback)
      end

      local function save_current_colorscheme()
        local current = vim.g.colors_name
        if current and current ~= "" then pcall(vim.fn.writefile, { current }, state_file) end
      end

      load_saved_colorscheme()
      save_current_colorscheme()

      local group = vim.api.nvim_create_augroup("PersistColorscheme", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = save_current_colorscheme,
      })
    end,
  },
}
