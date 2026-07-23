local uv = vim.uv

local function write_file(path, content)
  local fd = assert(uv.fs_open(path, "w", 420))
  assert(uv.fs_write(fd, content, 0))
  assert(uv.fs_close(fd))
end

local function assert_ok(cond, msg)
  if not cond then error(msg) end
end

local tmp_md = "/tmp/ts_migration_smoke.md"
local tmp_tsx = "/tmp/ts_migration_smoke.tsx"

write_file(tmp_md, "# Smoke\n\n```tsx\nconst a = 1\n```\n")
write_file(tmp_tsx, "export const App = () => <div>Hello</div>;\n")

assert_ok(vim.fn.exists(":TSInstall") == 2, "TSInstall command is missing")

vim.cmd("edit " .. tmp_md)
vim.cmd("set filetype=markdown")
pcall(vim.treesitter.start)
vim.wait(120)

vim.cmd("edit " .. tmp_tsx)
vim.cmd("set filetype=typescriptreact")
pcall(vim.treesitter.start)
vim.wait(120)

print("SMOKE_OK")
