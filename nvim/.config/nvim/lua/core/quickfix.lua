local api  = vim.api
local fn = vim.fn
local map = vim.keymap.set
local diagnostic = vim.diagnostic

local M = {}

-- Toggle quickfix window

function M.toggle()
  local list = fn.getqflist({
    winid = 0,
    size = 0,
  })

  if list.winid > 0 then
    vim.cmd.cclose()
    return
  end

  if list.size == 0 then
    vim.notify(
      "Quickfix list is empty",
      vim.log.levels.INFO
    )

    return
  end

  vim.cmd.copen()
end

-- Toggle location list window

function M.toggle_location()
  local list = fn.getloclist(0, {
    winid = 0,
    size = 0,
  })

  if list.winid > 0 then
    vim.cmd.lclose()
    return
  end

  if list.size == 0 then
    vim.notify(
      "Location list is empty",
      vim.log.levels.INFO
    )

    return
  end

  vim.cmd.lopen()
end

-- Publish quickfix results

function M.set(title, items, context)
  local result = fn.setqflist({}, " ", {
    title = title,
    items = items,
    context = context or {},
  })

  if result ~= 0 then
    vim.notify(
      "Failed to create quickfix list",
      vim.log.levels.ERROR
    )

    return
  end

  vim.cmd.cwindow()
end

-- Window toggles

map("n", "<leader>xq", M.toggle, {
  desc = "Toggle quickfix",
})

map("n", "<leader>xl", M.toggle_location, {
  desc = "Toggle location list",
})

-- Quickfix navigation

map("n", "]q", "<cmd>cnext<CR>", {
  desc = "Next quickfix entry",
})

map("n", "[q", "<cmd>cprev<CR>", {
  desc = "Previous quickfix entry",
})

-- Location list navigation

map("n", "]l", "<cmd>lnext<CR>", {
  desc = "Next location entry",
})

map("n", "[l", "<cmd>lprev<CR>", {
  desc = "Previous location entry",
})

-- Buffer diagnostics

map("n", "<leader>xd", function()
  diagnostic.setloclist({
    title = "Buffer Diagnostics",
    open = true,
  })
end, {
  desc = "Buffer diagnostics",
})

-- All known diagnostics

map("n", "<leader>xw", function()
  diagnostic.setqflist({
    title = "All Diagnostics",
    open = true,
  })
end, {
  desc = "All diagnostics",
})

-- Errors only

map("n", "<leader>xe", function()
  diagnostic.setqflist({
    title = "Errors",
    severity = diagnostic.severity.ERROR,
    open = true,
  })
end, {
  desc = "All errors",
})

-- Autocommands

local group = api.nvim_create_augroup(
  "NativeQuickfix",
  { clear = true }
)

-- Automatically open quickfix results

api.nvim_create_autocmd("QuickFixCmdPost", {
  group = group,

  pattern = {
    "make",
    "grep",
    "grepadd",
    "vimgrep",
    "vimgrepadd",
  },

  desc = "Open quickfix results",

  callback = function()
    vim.cmd.cwindow()
  end,
})

-- Automatically open location results

api.nvim_create_autocmd("QuickFixCmdPost", {
  group = group,

  pattern = {
    "lmake",
    "lgrep",
    "lgrepadd",
    "lvimgrep",
    "lvimgrepadd",
  },

  desc = "Open location results",

  callback = function()
    vim.cmd.lwindow()
  end,
})

-- Quickfix window appearance

api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "qf",

  desc = "Configure quickfix window",

  callback = function(event)
    vim.bo[event.buf].buflisted = false

    vim.wo.number = true
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.wo.foldcolumn = "0"
    vim.wo.cursorline = true
    vim.wo.cursorcolumn = false
    vim.wo.wrap = false
    vim.wo.list = false
    vim.wo.spell = false
    vim.wo.winfixheight = true

    map("n", "q", "<cmd>close<CR>", {
      buf = event.buf,
      silent = true,
      desc = "Close results",
    })
  end,
})

return M
