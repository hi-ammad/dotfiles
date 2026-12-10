local path = require("utils.path")
local fn = vim.fn
local fs = vim.fs
local lsp = vim.lsp

local function native_tsc(root)
  if not root then
    return nil
  end

  local directory = root
  local boundary = fs.root(root, ".git") or root

  while directory do
    local executable = fs.joinpath(
      directory,
      "node_modules",
      ".bin",
      "tsc"
    )

    local manifest = fs.joinpath(
      directory,
      "node_modules",
      "typescript",
      "package.json"
    )

    if fn.executable(executable) == 1
      and fn.filereadable(manifest) == 1
    then
      local ok, package = pcall(function()
        return vim.json.decode(
          table.concat(fn.readfile(manifest), "\n")
        )
      end)

      if ok
        and type(package) == "table"
        and type(package.version) == "string"
      then
        local major = tonumber(
          package.version:match("^%d+")
        )

        if major and major >= 7 then
          return executable
        end
      end

      return nil
    end

    if directory == boundary then
      break
    end

    local parent = fs.dirname(directory)

    if not parent or parent == directory then
      break
    end

    directory = parent
  end

  return nil
end

return {
  cmd = function(dispatchers, config)
    local tsc = native_tsc(config.root_dir)
    local command

    if tsc then
      command = {
        tsc,
        "--lsp",
        "--stdio",
      }
    else
      local executable = path.executable(
        "typescript-language-server"
      )

      if not executable then
        error("TypeScript language server is not installed")
      end

      command = {
        executable,
        "--stdio",
      }
    end

    return lsp.rpc.start(command, dispatchers, {
      cwd = config.root_dir,
    })
  end,

  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
  },

  root_markers = {
    "tsconfig.json",
    "jsconfig.json",
    "package.json",
    ".git",
  },

  init_options = {
    hostInfo = "neovim",

    tsserver = {
      fallbackPath = fs.joinpath(
        path.tools,
        "node_modules",
        "typescript",
        "lib",
        "tsserver.js"
      ),
    },
  },
}
