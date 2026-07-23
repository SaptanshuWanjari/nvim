local M = {}

M.large_buf = {
  size = 1024 * 256,
  lines = 10000,
}

function M.is_large_buf(bufnr, limits)
  bufnr = bufnr or 0
  limits = vim.tbl_extend("force", M.large_buf, limits or {})

  local line_count = vim.api.nvim_buf_line_count(bufnr)
  if limits.lines and line_count > limits.lines then return true end

  local name = vim.api.nvim_buf_get_name(bufnr)
  if name ~= "" and limits.size then
    local stat = vim.uv.fs_stat(name)
    if stat and stat.size > limits.size then return true end
  end

  return false
end

function M.markdown_preview_allowed(bufnr)
  return not M.is_large_buf(bufnr, { size = 1024 * 180, lines = 2500 })
end

return M
