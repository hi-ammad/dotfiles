local M = {}

local api = vim.api
local fs = vim.fs
local lsp = vim.lsp
local diagnostic = vim.diagnostic
local severity = diagnostic.severity

-- Editor modes

local modes = {
  n = { "NORMAL", "StatusNormal" },
  i = { "INSERT", "StatusInsert" },
  v = { "VISUAL", "StatusVisual" },
  V = { "V-LINE", "StatusVisual" },

  ["\22"] = { "V-BLOCK", "StatusVisual" },

  R = { "REPLACE", "StatusReplace" },
  c = { "COMMAND", "StatusCommand" },
  t = { "TERMINAL", "StatusTerminal" },

  s = { "SELECT", "StatusVisual" },
  S = { "S-LINE", "StatusVisual" },

  ["\19"] = { "S-BLOCK", "StatusVisual" },
}

-- Filetype icons

local filetypes = {
  javascript = " JS",
  javascriptreact = " JSX",

  typescript = " TS",
  typescriptreact = " TSX",

  html = " HTML",
  css = " CSS",
  scss = " SCSS",

  json = " JSON",
  jsonc = " JSONC",

  yaml = " YAML",
  toml = " TOML",

  lua = " Lua",

  sh = " Shell",
  bash = " Bash",
  zsh = " Zsh",

  markdown = " Markdown",
  dockerfile = "󰡨 Docker",

  sql = " SQL",
  graphql = "󰡷 GraphQL",
  prisma = " Prisma",

  python = " Python",
  c = " C",
  cpp = " C++",
  rust = " Rust",
  go = " Go",

  git = " Git",
  gitcommit = " Commit",
  gitconfig = " Git Config",

  netrw = "󰉋 Explorer",
  help = "󰋖 Help",
  qf = "󰁨 Quickfix",
}

-- Diagnostic definitions

local diagnostic_types = {
  { severity.ERROR, "StatusError", "" },
  { severity.WARN, "StatusWarning", "" },
  { severity.INFO, "StatusInfo", "" },
  { severity.HINT, "StatusHint", "󰌵" },
}

-- Cached state

local buffer_roots = {}
local git_cache = {}
local git_pending = {}
local git_dirty = {}

local diagnostic_cache = {}
local lsp_cache = {}

local has_git = vim.fn.executable("git") == 1
local redraw_pending = false

-- Utilities

local function escape(value)
  return (tostring(value):gsub("%%", "%%%%"))
end

local function highlight(group, value)
  return "%#" .. group .. "#"
    .. escape(value)
    .. "%#StatusLine#"
end

local function redraw()
  if redraw_pending then
    return
  end

  redraw_pending = true

  vim.schedule(function()
    redraw_pending = false
    vim.cmd.redrawstatus()
  end)
end

local function current_buffer()
  local win = tonumber(vim.g.statusline_winid)

  if win and api.nvim_win_is_valid(win) then
    return api.nvim_win_get_buf(win)
  end

  return api.nvim_get_current_buf()
end

local function current_mode()
  local mode = api.nvim_get_mode().mode

  return modes[mode]
    or modes[mode:sub(1, 1)]
    or modes.n
end

-- Git state

local function resolve_root(buf)
  if not api.nvim_buf_is_valid(buf) then
    return nil
  end

  if vim.bo[buf].buftype ~= "" then
    return nil
  end

  if vim.bo[buf].filetype == "netrw" then
    return nil
  end

  local filename = api.nvim_buf_get_name(buf)

  if filename == "" then
    return nil
  end

  return fs.root(filename, ".git")
end

local function release_root(root)
  if not root then
    return
  end

  for _, candidate in pairs(buffer_roots) do
    if candidate == root then
      return
    end
  end

  git_cache[root] = nil
  git_dirty[root] = nil
end

local function refresh_git(buf, force)
  if not has_git then
    return
  end

  if force or buffer_roots[buf] == nil then
    local previous = buffer_roots[buf]

    buffer_roots[buf] = resolve_root(buf) or false

    if previous ~= buffer_roots[buf] then
      release_root(previous)
    end
  end

  local root = buffer_roots[buf]

  if not root then
    return
  end

  if git_pending[root] then
    if force then
      git_dirty[root] = true
    end

    return
  end

  if not force and git_cache[root] ~= nil then
    return
  end

  git_pending[root] = true

  local ok = pcall(vim.system, {
    "git",
    "-C",
    root,
    "rev-parse",
    "--abbrev-ref",
    "HEAD",
  }, {
    text = true,
    timeout = 2000,
  }, function(result)
    vim.schedule(function()
      git_pending[root] = nil

      if result.code == 0 then
        git_cache[root] = vim.trim(result.stdout or "")
      else
        git_cache[root] = ""
      end

      release_root(root)
      redraw()

      if git_dirty[root] then
        git_dirty[root] = nil

        for candidate, candidate_root in pairs(buffer_roots) do
          if candidate_root == root
            and api.nvim_buf_is_valid(candidate)
          then
            refresh_git(candidate, true)
            break
          end
        end
      end
    end)
  end)

  if not ok then
    git_pending[root] = nil
    git_dirty[root] = nil
  end
end

-- Diagnostic state

local function refresh_diagnostics(buf)
  if not api.nvim_buf_is_valid(buf) then
    return
  end

  local counts = diagnostic.count(buf)
  local segments = {}

  for _, definition in ipairs(diagnostic_types) do
    local count = counts[definition[1]] or 0

    if count > 0 then
      segments[#segments + 1] = highlight(
        definition[2],
        " " .. definition[3] .. " " .. count
      )
    end
  end

  diagnostic_cache[buf] = table.concat(segments)
end

-- LSP state

local function refresh_lsp(buf)
  if not api.nvim_buf_is_valid(buf) then
    return
  end

  local count = #lsp.get_clients({
    bufnr = buf,
  })

  lsp_cache[buf] = count > 0
    and highlight("StatusLsp", " ● LSP " .. count .. " ")
    or ""
end

-- Git segment

local function git_branch(buf)
  local root = buffer_roots[buf]
  local branch = root and git_cache[root]

  if not branch or branch == "" then
    return ""
  end

  return highlight(
    "StatusGit",
    "  " .. branch .. " "
  )
end

-- Filename segment

local function filename(buf)
  local name = api.nvim_buf_get_name(buf)
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype

  if ft == "netrw" then
    name = "Explorer"
  elseif ft == "qf" then
    name = "Quickfix"
  elseif bt == "terminal" then
    name = "Terminal"
  elseif name == "" then
    name = "[No Name]"
  else
    name = vim.fn.fnamemodify(name, ":~:.")
  end

  local result = highlight(
    "StatusFile",
    " 󰈙 " .. name .. " "
  )

  if vim.bo[buf].modified then
    result = result .. highlight(
      "StatusModified",
      "● "
    )
  end

  if vim.bo[buf].readonly then
    result = result .. highlight(
      "StatusWarning",
      " "
    )
  end

  return result
end

-- Indentation segment

local function indentation(buf)
  if vim.bo[buf].buftype ~= "" then
    return ""
  end

  if vim.bo[buf].filetype == "netrw" then
    return ""
  end

  local size = vim.bo[buf].shiftwidth

  if size == 0 then
    size = vim.bo[buf].tabstop
  end

  local kind = vim.bo[buf].expandtab
    and "Spaces"
    or "Tabs"

  return highlight(
    "StatusMuted",
    " " .. kind .. ":" .. size .. " "
  )
end

-- Filetype segment

local function filetype(buf)
  local ft = vim.bo[buf].filetype

  if ft == "" then
    return ""
  end

  return highlight(
    "StatusFiletype",
    " " .. (filetypes[ft] or ft) .. " "
  )
end

-- Render statusline

function M.render()
  local buf = current_buffer()
  local mode = current_mode()

  local left = {
    highlight(mode[2], " " .. mode[1] .. " "),
    git_branch(buf),
    "%<",
    filename(buf),
    diagnostic_cache[buf] or "",
  }

  local right = {
    lsp_cache[buf] or "",
  }

  if vim.o.columns >= 110 then
    right[#right + 1] = indentation(buf)
  end

  right[#right + 1] = filetype(buf)

  right[#right + 1] = "%#StatusPosition#"
  right[#right + 1] = " %l:%c "

  right[#right + 1] = "%#" .. mode[2] .. "#"
  right[#right + 1] = " %p%% "

  right[#right + 1] = "%#StatusLine#"

  return table.concat(left)
    .. "%="
    .. table.concat(right)
end

-- Lifecycle

local function initialize_buffer(buf)
  refresh_git(buf, false)
  refresh_diagnostics(buf)
  refresh_lsp(buf)
end

local group = api.nvim_create_augroup("NativeStatusline", {
  clear = true,
})

api.nvim_create_autocmd("BufEnter", {
  group = group,
  desc = "Initialize statusline state",

  callback = function(event)
    initialize_buffer(event.buf)
    redraw()
  end,
})

api.nvim_create_autocmd({
  "BufWritePost",
  "BufFilePost",
}, {
  group = group,
  desc = "Refresh Git state after file changes",

  callback = function(event)
    refresh_git(event.buf, true)
    redraw()
  end,
})

api.nvim_create_autocmd({
  "FocusGained",
  "TermLeave",
  "DirChanged",
}, {
  group = group,
  desc = "Refresh active repository state",

  callback = function()
    refresh_git(api.nvim_get_current_buf(), true)
    redraw()
  end,
})

api.nvim_create_autocmd("DiagnosticChanged", {
  group = group,
  desc = "Update diagnostic statusline segment",

  callback = function(event)
    refresh_diagnostics(event.buf)
    redraw()
  end,
})

api.nvim_create_autocmd({
  "LspAttach",
  "LspDetach",
}, {
  group = group,
  desc = "Update LSP statusline segment",

  callback = function(event)
    local buf = event.buf

    vim.schedule(function()
      refresh_lsp(buf)
      redraw()
    end)
  end,
})

api.nvim_create_autocmd({
  "ModeChanged",
  "FileType",
}, {
  group = group,
  desc = "Refresh statusline presentation",
  callback = redraw,
})

api.nvim_create_autocmd("OptionSet", {
  group = group,
  pattern = "modified",
  desc = "Refresh buffer modification indicator",
  callback = redraw,
})

api.nvim_create_autocmd("BufWipeout", {
  group = group,
  desc = "Release buffer statusline state",

  callback = function(event)
    local root = buffer_roots[event.buf]

    buffer_roots[event.buf] = nil
    diagnostic_cache[event.buf] = nil
    lsp_cache[event.buf] = nil

    release_root(root)
  end,
})

-- Configuration

vim.o.statusline =
  "%!v:lua.require'core.statusline'.render()"

-- Initial state

initialize_buffer(api.nvim_get_current_buf())

return M
