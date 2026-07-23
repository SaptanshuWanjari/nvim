-- This file simply bootstraps the installation of Lazy.nvim and then calls other files for execution
-- This file doesn't necessarily need to be touched, BE CAUTIOUS editing this file and proceed at your own risk.
local lazypath = vim.env.LAZY or vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not (vim.env.LAZY or (vim.uv or vim.loop).fs_stat(lazypath)) then
  -- stylua: ignore
  local result = vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
  if vim.v.shell_error ~= 0 then
    -- stylua: ignore
    vim.api.nvim_echo({ { ("Error cloning lazy.nvim:\n%s\n"):format(result), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
    vim.fn.getchar()
    vim.cmd.quit()
  end
end

vim.opt.rtp:prepend(lazypath)
vim.opt.shortmess:append "A"

-- Compatibility shim: Telescope 0.1.x still calls `nvim-treesitter.parsers.ft_to_lang`,
-- which is removed in newer nvim-treesitter/Neovim APIs.
local function patch_treesitter_ft_to_lang()
  local ok_parsers, ts_parsers = pcall(require, "nvim-treesitter.parsers")
  if ok_parsers and type(ts_parsers.ft_to_lang) ~= "function" then
    ts_parsers.ft_to_lang = function(ft)
      local ok_lang, lang = pcall(vim.treesitter.language.get_lang, ft)
      if ok_lang and type(lang) == "string" and lang ~= "" then return lang end
      return ft
    end
  end
end

vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = "*.mmd",
  callback = function()
    local input = vim.fn.expand "%:p"
    local output = vim.fn.expand "%:r" .. ".png"

    vim.fn.system {
      "mmdc",
      "-i",
      input,
      "-o",
      output,
      "-t",
      "default",
      "-b",
      "white",
      "-s",
      "2",
    }

    print("Rendered: " .. output)
  end,
})

vim.api.nvim_create_autocmd("User", {
  pattern = "LazyLoad",
  callback = function(ev)
    if ev.data == "nvim-treesitter" then patch_treesitter_ft_to_lang() end
  end,
})

-- Use worktree-local lockfile and plugin root during migration runs.
if vim.env.NVIM_TS_MIGRATION == "1" then
  local config_dir = vim.fn.stdpath "config"
  local data_dir = vim.fn.stdpath "data"
  vim.g.lazy_lockfile = config_dir .. "/lazy-lock.migration.json"
  vim.g.lazy_root = data_dir .. "/lazy-migration"
end

-- validate that lazy is available
if not pcall(require, "lazy") then
  -- stylua: ignore
  vim.api.nvim_echo({ { ("Unable to load lazy from: %s\n"):format(lazypath), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
  vim.fn.getchar()
  vim.cmd.quit()
end

require "lazy_setup"
require "polish"
