local M = {}

local fn = vim.fn
local fs = vim.fs
local join = fs.joinpath

-- XDG directories
M.config = fn.stdpath("config")
M.data = fn.stdpath("data")
M.state = fn.stdpath("state")
M.cache = fn.stdpath("cache")

-- Dependencies
M.tools = join(M.data, "tools")
M.node_bin = join(M.tools, "node_modules", ".bin")
M.bin = join(M.data, "bin")
M.lib = join(M.data, "lib")

-- Tree-sitter
M.parsers = join(M.data, "parser")
M.queries = join(M.data, "queries")

-- Persistent state
M.undo = join(M.state, "undo")
M.swap = join(M.state, "swap")
M.backup = join(M.state, "backup")
M.sessions = join(M.state, "sessions")

local function is_executable(filename)
  return fn.executable(filename) == 1
end

-- Resolve isolated Neovim executable
function M.executable(name)
  local candidates = {
    join(M.bin, name),
    join(M.node_bin, name),
  }

  for _, candidate in ipairs(candidates) do
    if is_executable(candidate) then
      return candidate
    end
  end

  return nil
end

-- Resolve project-local executable Monorepo
function M.project_executable(name, root)
  root = root
    or fs.root(0, { "package.json", ".git" })
    or fn.getcwd()

  local directory = fs.normalize(fn.fnamemodify(root, ":p"))
  local boundary = fs.root(directory, ".git") or directory

  while directory do
    local candidate = join(
      directory,
      "node_modules",
      ".bin",
      name
    )

    if is_executable(candidate) then
      return candidate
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

-- Project first, Neovim fallback second
function M.resolve(name, root)
  return M.project_executable(name, root)
    or M.executable(name)
end

return M
