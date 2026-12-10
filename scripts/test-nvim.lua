-- Native Neovim behavioural regression tests.

local api = vim.api
local buffer = require("utils.buffer")
local picker = require("core.picker")

local passed = 0

local function test(name, callback)
  callback()
  passed = passed + 1
  print("[PASS] " .. name)
end

local function wait_for(condition)
  assert(
    vim.wait(2000, condition, 10),
    "Timed out waiting for expected state"
  )
end

local function invoke(key)
  local mapping = vim.fn.maparg(key, "n", false, true)

  assert(
    type(mapping.callback) == "function",
    "Missing picker mapping: " .. key
  )

  mapping.callback()
end

local function set_query(query)
  local buf = api.nvim_get_current_buf()

  api.nvim_buf_set_lines(buf, 0, -1, false, { query })

  api.nvim_exec_autocmds("TextChanged", {
    buffer = buf,
  })
end

local function has_result(expected)
  for _, win in ipairs(api.nvim_list_wins()) do
    if api.nvim_win_get_config(win).relative ~= "" then
      local buf = api.nvim_win_get_buf(win)
      local lines = api.nvim_buf_get_lines(buf, 0, -1, false)

      if vim.tbl_contains(lines, expected) then
        return true
      end
    end
  end

  return false
end

test("Regular buffer detection", function()
  local buf = api.nvim_create_buf(true, false)

  assert(buffer.is_file_buffer(buf))

  api.nvim_buf_delete(buf, { force = true })
end)

test("Scratch buffer exclusion", function()
  local buf = api.nvim_create_buf(false, true)

  assert(not buffer.is_file_buffer(buf))

  api.nvim_buf_delete(buf, { force = true })
end)

test("Modified buffer protection", function()
  local buf = api.nvim_create_buf(true, false)

  api.nvim_buf_set_lines(buf, 0, -1, false, {
    "Unsaved changes",
  })

  assert(vim.bo[buf].modified)

  buffer.delete(buf)

  assert(api.nvim_buf_is_valid(buf))
  assert(vim.bo[buf].modified)

  api.nvim_buf_delete(buf, { force = true })
end)

test("Picker filtering and cleanup", function()
  local origin = api.nvim_get_current_win()
  local windows = #api.nvim_list_wins()
  local selected

  picker.open({
    title = "Regression Test",
    items = {
      { label = "alpha", value = 1 },
      { label = "beta", value = 2 },
    },
    on_select = function(value)
      selected = value
    end,
  })

  assert(#api.nvim_list_wins() == windows + 2)

  set_query("beta")

  assert(has_result("beta"))

  invoke("<CR>")

  assert(selected == 2)
  assert(#api.nvim_list_wins() == windows)
  assert(api.nvim_get_current_win() == origin)
end)

test("Debounce and stale callback protection", function()
  local requests = {}

  picker.open({
    title = "Async Regression",
    live = true,

    search = function(query, callback)
      requests[#requests + 1] = {
        query = query,
        callback = callback,
      }
    end,
  })

  set_query("first")
  set_query("second")
  set_query("latest")

  wait_for(function()
    return #requests > 0
  end)

  assert(#requests == 1)
  assert(requests[1].query == "latest")

  set_query("new")

  wait_for(function()
    return #requests == 2
  end)

  requests[2].callback({
    { label = "current-result", value = 2 },
  })

  requests[1].callback({
    { label = "stale-result", value = 1 },
  })

  assert(has_result("current-result"))
  assert(not has_result("stale-result"))

  invoke("<Esc>")
end)

test("Late callback after picker close", function()
  local callback
  local windows = #api.nvim_list_wins()

  picker.open({
    title = "Cleanup Regression",
    live = true,

    search = function(_, done)
      callback = done
    end,
  })

  set_query("pending")

  wait_for(function()
    return callback ~= nil
  end)

  invoke("<Esc>")

  callback({
    { label = "late-result", value = 1 },
  })

  assert(#api.nvim_list_wins() == windows)
end)

test("Statusline rendering", function()
  local statusline = require("core.statusline")
  local rendered = statusline.render()

  assert(type(rendered) == "string")
  assert(#rendered > 0)

  local evaluated = api.nvim_eval_statusline(rendered, {
    maxwidth = 120,
  })

  assert(type(evaluated.str) == "string")
end)

test("Statusline modified indicator", function()
  local statusline = require("core.statusline")
  local origin = api.nvim_get_current_buf()
  local buf = api.nvim_create_buf(true, false)

  api.nvim_set_current_buf(buf)

  vim.bo[buf].modified = false

  assert(not statusline.render():find(
    "%#StatusModified#",
    1,
    true
  ))

  api.nvim_buf_set_lines(buf, 0, -1, false, {
    "Modified content",
  })

  assert(statusline.render():find(
    "%#StatusModified#",
    1,
    true
  ))

  vim.bo[buf].modified = false

  assert(not statusline.render():find(
    "%#StatusModified#",
    1,
    true
  ))

  api.nvim_set_current_buf(origin)
  api.nvim_buf_delete(buf, { force = true })
end)

print(string.format(
  "[PASS] All %d Neovim behavioural tests",
  passed
))
