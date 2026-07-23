local jdtls = require "jdtls"

local home = os.getenv "HOME"
local mason = vim.fn.stdpath "data" .. "/mason/packages"

local function get_java_home()
  local java_exec = vim.fn.exepath "java"
  if java_exec == "" then return nil end

  local resolved = vim.fn.resolve(java_exec)
  if resolved == "" then resolved = java_exec end

  return vim.fn.fnamemodify(resolved, ":h:h")
end

local function get_runtime_name(java_home)
  local version = java_home:match "java%-([%d%.]+)" or java_home:match "jdk%-?([%d%.]+)"
  local major = version and version:match "^(%d+)"
  if not major then return nil end
  if major == "1" and version:match "^1%.8" then return "JavaSE-1.8" end
  return "JavaSE-" .. major
end

local root_markers = {
  ".git",
  "mvnw",
  "gradlew",
  "pom.xml",
  "build.gradle",
}

local root_dir = require("jdtls.setup").find_root(root_markers)
if root_dir == "" then return end

local workspace_dir = home .. "/.local/share/eclipse/" .. vim.fn.fnamemodify(root_dir, ":p:h:t")

local bundles = {}
local debug_plugin =
  vim.fn.glob(mason .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true)
if debug_plugin ~= "" then table.insert(bundles, debug_plugin) end

local test_plugins = vim.fn.glob(mason .. "/java-test/extension/server/*.jar", true)
if test_plugins ~= "" then vim.list_extend(bundles, vim.split(test_plugins, "\n", { trimempty = true })) end

local java_home = get_java_home()
local runtime_name = java_home and get_runtime_name(java_home)

local config = {
  cmd = {
    "java",

    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ERROR",
    "-Xms1g",

    "--add-modules=ALL-SYSTEM",
    "--add-opens",
    "java.base/java.util=ALL-UNNAMED",
    "--add-opens",
    "java.base/java.lang=ALL-UNNAMED",

    "-jar",
    vim.fn.glob(mason .. "/jdtls/plugins/org.eclipse.equinox.launcher_*.jar"),

    "-configuration",
    mason .. "/jdtls/config_linux",

    "-data",
    workspace_dir,
  },

  root_dir = root_dir,

  init_options = {
    bundles = bundles,
  },
}

if java_home and runtime_name then
  config.settings = {
    java = {
      configuration = {
        runtimes = {
          {
            name = runtime_name,
            path = java_home,
            default = true,
          },
        },
      },
    },
  }
end

jdtls.start_or_attach(config)

local dap = require "dap"
dap.configurations.java = dap.configurations.java or {}

local function has_dap_config(name)
  for _, config_item in ipairs(dap.configurations.java) do
    if config_item.name == name then return true end
  end
  return false
end

if not has_dap_config "Launch current class" then
  table.insert(dap.configurations.java, 1, {
    type = "java",
    request = "launch",
    name = "Launch current class",
    cwd = root_dir,
    console = "integratedTerminal",
  })
end

if not has_dap_config "Attach to 127.0.0.1:5005" then
  table.insert(dap.configurations.java, {
    type = "java",
    request = "attach",
    name = "Attach to 127.0.0.1:5005",
    hostName = "127.0.0.1",
    port = 5005,
  })
end

jdtls.setup_dap {
  hotcodereplace = "auto",
  config_overrides = {
    console = "integratedTerminal",
  },
}
