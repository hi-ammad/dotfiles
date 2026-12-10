local api = vim.api
local fn = vim.fn
local autocmd = api.nvim_create_autocmd

local group = api.nvim_create_augroup("NativeEditor", {
  clear = true,
})

-- Highlight yanked text
autocmd("TextYankPost", {
  group = group,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank({
      higroup = "IncSearch",
      timeout = 150,
    })
  end,
})

-- Restore last cursor position
autocmd("BufReadPost", {
  group = group,
  desc = "Restore last cursor position",
  callback = function(ev)
    local buf = ev.buf

    if vim.bo[buf].buftype ~= ""
      or vim.bo[buf].filetype == "gitcommit"
    then
      return
    end

    local win = api.nvim_get_current_win()

    if api.nvim_win_get_buf(win) ~= buf then
      return
    end

    local mark = api.nvim_buf_get_mark(buf, '"')
    local count = api.nvim_buf_line_count(buf)

    if mark[1] > 0 and mark[1] <= count then
      local line = api.nvim_buf_get_lines(
        buf, mark[1] - 1, mark[1], false
      )[1] or ""

      api.nvim_win_set_cursor(win, {
        mark[1],
        math.min(mark[2], #line),
      })
    end
  end,
})

-- Detect external file changes
autocmd({ "FocusGained", "BufEnter", "TermLeave" }, {
  group = group,
  desc = "Check external file changes",
  callback = function()
    if vim.bo.buftype == ""
      and fn.getcmdwintype() == ""
    then
      vim.cmd.checktime()
    end
  end,
})

-- Close utility windows
autocmd("FileType", {
  group = group,
  pattern = {
    "help",
    "qf",
    "man",
    "checkhealth",
    "lspinfo",
  },
  desc = "Configure utility buffers",
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false

    vim.keymap.set("n", "q", "<cmd>close<CR>", {
      buf = ev.buf,
      silent = true,
      desc = "Close utility window",
    })
  end,
})

-- Terminal appearance
autocmd("TermOpen", {
  group = group,
  desc = "Configure terminal window",
  callback = function()
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.wo.cursorline = false
  end,
})

-- Disable automatic comment continuation
autocmd("FileType", {
  group = group,
  desc = "Disable automatic comment continuation",
  callback = function()
    vim.opt_local.formatoptions:remove({
      "c",
      "r",
      "o",
    })
  end,
})
