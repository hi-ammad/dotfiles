local M = {}

local api = vim.api

function M.float(opts)
  opts = opts or {}

  local columns = vim.o.columns
  local lines = vim.o.lines - vim.o.cmdheight

  local width = math.max(1, math.min(
    math.floor(opts.width or columns * 0.6),
    columns - 4
  ))

  local height = math.max(1, math.min(
    math.floor(opts.height or lines * 0.4),
    lines - 4
  ))

  local row = math.max(0, math.floor(
    (lines - height - 2) / 2
  ))

  local col = math.max(0, math.floor(
    (columns - width - 2) / 2
  ))

  local buf = api.nvim_create_buf(false, true)

  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false

  local ok, win = pcall(api.nvim_open_win, buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = opts.border or "rounded",
  })

  if not ok then
    if api.nvim_buf_is_valid(buf) then
      api.nvim_buf_delete(buf, { force = true })
    end

    error(win)
  end

  return {
    buf = buf,
    win = win,
  }
end

return M
