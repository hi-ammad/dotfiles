local M = {}

local api = vim.api
local fn = vim.fn

function M.is_file_buffer(buf)
  return buf > 0
    and api.nvim_buf_is_valid(buf)
    and vim.bo[buf].buflisted
    and vim.bo[buf].buftype == ""
    and vim.bo[buf].filetype ~= "netrw"
end

local function find_replacement(buf)
  local alternate = fn.bufnr("#")

  if alternate ~= buf and M.is_file_buffer(alternate) then
    return alternate
  end

  for _, candidate in ipairs(api.nvim_list_bufs()) do
    if candidate ~= buf and M.is_file_buffer(candidate) then
      return candidate
    end
  end

  return api.nvim_create_buf(true, false)
end

function M.delete(buf)
  buf = buf or 0

  if buf == 0 then
    buf = api.nvim_get_current_buf()
  end

  if not M.is_file_buffer(buf) then
    vim.notify(
      "Not a regular file buffer",
      vim.log.levels.WARN
    )
    return
  end

  if vim.bo[buf].modified then
    vim.notify(
      "Save your changes before deleting the buffer",
      vim.log.levels.WARN
    )
    return
  end

  local windows = fn.win_findbuf(buf)

  if #windows > 0 then
    local replacement = find_replacement(buf)

    for _, win in ipairs(windows) do
      if api.nvim_win_is_valid(win)
        and api.nvim_win_get_buf(win) == buf
      then
        api.nvim_win_set_buf(win, replacement)
      end
    end
  end

  if api.nvim_buf_is_valid(buf) then
    api.nvim_buf_delete(buf, {
      force = false,
    })
  end
end

return M
