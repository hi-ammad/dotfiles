local M = {}

local api = vim.api
local fn = vim.fn
local icons = require("core.icons")

local LIMIT = 1000
local DEBOUNCE = 120
local WINBLEND = 0

local icon_ns = api.nvim_create_namespace("NativePickerIcons")
local match_ns = api.nvim_create_namespace("NativePickerMatch")
local selection_ns = api.nvim_create_namespace("NativePickerSelection")

local function create_buffer()
  local buf = api.nvim_create_buf(false, true)
  local bo = vim.bo[buf]

  bo.bufhidden = "wipe"
  bo.swapfile = false
  bo.autocomplete = false
  bo.complete = ""
  bo.omnifunc = ""
  bo.completefunc = ""

  return buf
end


-- Tokyo Night picker highlights

local function configure_highlights()
  local groups = {
    PickerNormal = { fg = "#c0caf5", bg = "NONE" },
    PickerBorder = { fg = "#414868", bg = "NONE" },
    PickerActiveBorder = { fg = "#7aa2f7", bg = "NONE" },
    PickerTitle = { fg = "#7aa2f7", bg = "NONE", bold = true },
    PickerSelection = { fg = "#c0caf5", bg = "#292e42" },
    PickerMatch = { fg = "#7dcfff", bold = true },
  }

  for name, definition in pairs(groups) do
    api.nvim_set_hl(0, name, definition)
  end
end

local function configure_window(win, active)
  local wo = vim.wo[win]

  wo.number = false
  wo.relativenumber = false
  wo.signcolumn = "no"
  wo.foldcolumn = "0"
  wo.wrap = false
  wo.list = false
  wo.spell = false
  wo.cursorline = false
  wo.winblend = WINBLEND

  wo.winhighlight = table.concat({
    "Normal:PickerNormal",
    "NormalNC:PickerNormal",
    "NormalFloat:PickerNormal",
    "FloatBorder:" .. (active and "PickerActiveBorder" or "PickerBorder"),
    "FloatTitle:PickerTitle",
  }, ",")
end

local function filter(items, query)
  local results = {}

  if query == "" then
    for i = 1, math.min(#items, LIMIT) do
      results[#results + 1] = items[i]
    end

    return results
  end

  local matched = fn.matchfuzzypos(items, query, {
    key = "label",
    limit = LIMIT,
  })

  for index, item in ipairs(matched[1]) do
    results[#results + 1] = {
      label = item.label,
      icon_path = item.icon_path,
      value = item.value,
      positions = matched[2][index],
    }
  end

  return results
end

function M.open(opts)
  configure_highlights()
  local origin = api.nvim_get_current_win()

  local items = opts.items or {}
  local results = {}
  local selected = 1
  local generation = 0
  local closed = false
  local timer

  local function cancel_timer()
    if timer and not timer:is_closing() then
      timer:stop()
      timer:close()
    end

    timer = nil
  end

  local columns = vim.o.columns
  local lines = vim.o.lines - vim.o.cmdheight

  if columns < 12 or lines < 10 then
    vim.notify("Editor is too small for picker", vim.log.levels.WARN)
    return
  end

  local width = math.max(10, math.floor(columns * 0.3))
  local height = math.max(7, math.floor(lines * 0.4))

  local row = math.max(0, math.floor((lines - height - 1) / 2))
  local col = math.max(0, math.floor((columns - width - 2) / 2))

  local input_buf
  local result_buf

  local input_win
  local result_win
  local close_autocmd

  -- Close picker and release resources

  local function close()
    if closed then
      return
    end

    closed = true
    generation = generation + 1

    cancel_timer()

    if close_autocmd then
      pcall(api.nvim_del_autocmd, close_autocmd)
      close_autocmd = nil
    end

    if opts.on_close then
      local ok, err = pcall(opts.on_close)

      if not ok then
        vim.notify(tostring(err), vim.log.levels.ERROR)
      end
    end

    if input_win and api.nvim_get_current_win() == input_win then
      vim.cmd.stopinsert()
    end

    for _, win in pairs({
      input = input_win,
      result = result_win,
    }) do
      if api.nvim_win_is_valid(win) then
        api.nvim_win_close(win, true)
      end
    end

    for _, buf in pairs({
      input = input_buf,
      result = result_buf,
    }) do
      if api.nvim_buf_is_valid(buf) then
        api.nvim_buf_delete(buf, { force = true })
      end
    end

    if api.nvim_win_is_valid(origin) then
      api.nvim_set_current_win(origin)
    end
  end

  -- Create floating windows

  local ok, err = pcall(function()
    input_buf = create_buffer()
    result_buf = create_buffer()

    result_win = api.nvim_open_win(result_buf, false, {
      relative = "editor",
      width = width,
      height = height - 4,
      row = row + 3,
      col = col,
      style = "minimal",
      border = "single",
      focusable = false,
      zindex = 50,
    })

    input_win = api.nvim_open_win(input_buf, true, {
      relative = "editor",
      width = width,
      height = 1,
      row = row,
      col = col,
      style = "minimal",
      border = "single",
      title = " " .. (opts.title or "Picker") .. " ",
      title_pos = "center",
      zindex = 51,
    })

    configure_window(input_win, true)
    configure_window(result_win, false)

    vim.bo[result_buf].modifiable = false
  end)

  if not ok then
    close()
    vim.notify(tostring(err), vim.log.levels.ERROR)
    return
  end

  local function is_active()
    return not closed
      and api.nvim_buf_is_valid(input_buf)
      and api.nvim_buf_is_valid(result_buf)
      and api.nvim_win_is_valid(input_win)
      and api.nvim_win_is_valid(result_win)
  end

  -- Render selection independently

  local function render_selection()
    if not is_active() then
      return
    end

    api.nvim_buf_clear_namespace(
      result_buf,
      selection_ns,
      0,
      -1
    )

    if #results == 0 then
      api.nvim_win_set_config(result_win, {
        title = " 0/0 ",
        title_pos = "right",
      })

      return
    end

    selected = math.max(1, math.min(selected, #results))

    api.nvim_buf_set_extmark(
      result_buf,
      selection_ns,
      selected - 1,
      0,
      {
        line_hl_group = "PickerSelection",
        priority = 100,
      }
    )

    api.nvim_win_set_cursor(result_win, {
      selected,
      0,
    })

    api.nvim_win_set_config(result_win, {
      title = string.format(" %d/%d ", selected, #results),
      title_pos = "right",
    })
  end

  -- Render matched characters

  local function render_matches()
    api.nvim_buf_clear_namespace(
      result_buf,
      match_ns,
      0,
      -1
    )

    for index, item in ipairs(results) do
      for _, position in ipairs(item.positions or {}) do
        local start_col = fn.byteidxcomp(item.label, position)
        local end_col = fn.byteidxcomp(item.label, position + 1)

        if start_col >= 0 then
          if end_col < 0 then
            end_col = #item.label
          end

          if end_col > start_col then
            api.nvim_buf_set_extmark(
              result_buf,
              match_ns,
              index - 1,
              start_col,
              {
                end_col = end_col,
                hl_group = "PickerMatch",
                priority = 200,
              }
            )
          end
        end
      end
    end
  end

  -- Render result contents

  local function render_results(message)
    if not is_active() then
      return
    end

    local content = {}

    for _, item in ipairs(results) do
      content[#content + 1] = item.label
    end

    if #content == 0 then
      content = { message or "No results" }
    end

    vim.bo[result_buf].modifiable = true

    api.nvim_buf_set_lines(
      result_buf,
      0,
      -1,
      false,
      content
    )

    vim.bo[result_buf].modifiable = false

    api.nvim_buf_clear_namespace(result_buf, icon_ns, 0, -1)

    for index, item in ipairs(results) do
      if item.icon_path ~= nil then
        local icon, hl = icons.get(item.icon_path)
        api.nvim_buf_set_extmark(result_buf, icon_ns, index - 1, 0, {
          virt_text = { { icon .. " ", hl } },
          virt_text_pos = "inline",
        })
      end
    end

    render_matches()

    if #results == 0 then
      api.nvim_buf_set_extmark(
        result_buf,
        match_ns,
        0,
        0,
        {
          line_hl_group = "Comment",
        }
      )
    end

    render_selection()
  end

  -- Update search results

  local function update()
    if not is_active() then
      return
    end

    local query = api.nvim_buf_get_lines(
      input_buf,
      0,
      1,
      false
    )[1] or ""

    generation = generation + 1

    local current = generation

    cancel_timer()

    if opts.on_change then
      opts.on_change()
    end

    selected = 1

    if not opts.search then
      results = filter(items, query)
      render_results()
      return
    end

    results = {}

    render_results(
      query == "" and "Type to search..." or "Searching..."
    )

    timer = vim.defer_fn(function()
      if not is_active() or current ~= generation then
        return
      end

      timer = nil

      local success, search_err = pcall(
        opts.search,
        query,
        function(found)
          if not is_active() or current ~= generation then
            return
          end

          if opts.live then
            results = found or {}
          else
            items = found or {}
            results = filter(items, query)
          end

          selected = 1

          render_results(
            query == "" and "Type to search..." or nil
          )
        end
      )

      if not success and is_active() and current == generation then
        results = {}
        render_results("Search failed")
        vim.notify(tostring(search_err), vim.log.levels.ERROR)
      end
    end, DEBOUNCE)
  end

  -- Navigate results

  local function move(offset)
    if not is_active() or #results == 0 then
      return
    end

    selected = ((selected - 1 + offset) % #results) + 1

    render_selection()
  end

  -- Confirm selection

  local function confirm()
    local item = results[selected]

    if not item then
      return
    end

    close()

    if opts.on_select then
      opts.on_select(item.value)
    end
  end

  local function export()
    if not opts.on_export or #results == 0 then
      return
    end

    local items = vim.tbl_map(function(item)
      return item.value
    end, results)

    close()

    opts.on_export(items)
  end

  -- Buffer-local mappings

  local function map(lhs, rhs)
    vim.keymap.set({ "n", "i" }, lhs, rhs, {
      buf = input_buf,
      silent = true,
      nowait = true,
    })
  end

  map("<C-n>", function()
    move(1)
  end)

  map("<C-p>", function()
    move(-1)
  end)

  map("<Down>", function()
    move(1)
  end)

  map("<Up>", function()
    move(-1)
  end)

  map("<CR>", confirm)
  map("<Esc>", close)
  map("<C-c>", close)

  vim.keymap.set({ "n", "i" }, "<C-q>", export, {
    buf = input_buf,
    silent = true,
    nowait = true,
    desc = "Export results to quickfix",
  })

  -- Search input events

  api.nvim_create_autocmd({
    "TextChanged",
    "TextChangedI",
  }, {
    buffer = input_buf,
    callback = update,
    desc = "Update picker results",
  })

  -- Cleanup when either window closes

  close_autocmd = api.nvim_create_autocmd("WinClosed", {
    pattern = {
      tostring(input_win),
      tostring(result_win),
    },
    once = true,
    callback = function()
      close_autocmd = nil
      vim.schedule(close)
    end,
    desc = "Cleanup picker resources",
  })

  update()

  vim.cmd.startinsert()
end

return M
