local M = {}

local health = vim.health
local fn = vim.fn
local fs = vim.fs

local function check_executable(name)
  local executable = fn.exepath(name)

  if executable ~= "" then
    health.ok(name .. ": " .. executable)
  else
    health.error(name .. " is not installed")
  end
end

local function check_directory(name, directory)
  if fn.isdirectory(directory) == 1 then
    health.ok(name .. ": " .. directory)
  else
    health.error(name .. " is missing: " .. directory)
  end
end

function M.check()
  health.start("Neovim Version")

  if fn.has("nvim-0.12") == 1 then
    health.ok("Neovim >= 0.12")
  else
    health.error("Neovim >= 0.12 is required")
  end

  health.info("Lua runtime: " .. jit.version)

  health.start("System Dependencies")

  for _, name in ipairs({
    "git",
    "rg",
    "fd",
    "node",
    "bun",
  }) do
    check_executable(name)
  end

  health.start("Clipboard")

  if vim.env.WAYLAND_DISPLAY then
    check_executable("wl-copy")
    check_executable("wl-paste")
  else
    health.info("Wayland session not detected")
  end

  health.start("Editor-managed Tools")

  local path = require("utils.path")

  for _, name in ipairs({
    "typescript-language-server",
    "vscode-html-language-server",
    "vscode-css-language-server",
    "vscode-json-language-server",
    "tailwindcss-language-server",
    "bash-language-server",
    "yaml-language-server",
    "emmet-language-server",
    "docker-langserver",
    "biome",
    "tsc",
  }) do
    local executable = path.executable(name)

    if executable then
      health.ok(name .. ": " .. executable)
    else
      health.error(name .. " is missing", {
        "Run the configuration bootstrap script",
      })
    end
  end

  health.start("Tree-sitter")

  check_directory(
    "Parser directory",
    fs.joinpath(path.data, "parser")
  )

  check_directory(
    "Query directory",
    fs.joinpath(path.data, "queries")
  )

  health.start("Persistent Undo")

  if vim.o.undofile then
    health.ok("Persistent undo enabled")
  else
    health.error("Persistent undo is disabled")
  end

  check_directory("Undo directory", path.undo)

  health.start("Editor Configuration")

  if vim.g.colors_name == "native" then
    health.ok("Native colorscheme loaded")
  else
    health.warn("Native colorscheme is not active")
  end

  if vim.o.autocomplete then
    health.ok("Native autocompletion enabled")
  else
    health.warn("Native autocompletion is disabled")
  end

  if vim.o.findfunc ~= "" then
    health.ok("Custom findfunc configured")
  else
    health.warn("Custom findfunc is not configured")
  end
end

return M
