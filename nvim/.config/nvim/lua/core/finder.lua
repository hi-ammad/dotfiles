local M = {}

local api = vim.api
local fn = vim.fn
local map = vim.keymap.set
local picker = require("core.picker")
local quickfix = require("core.quickfix")
local buffer = require("utils.buffer")

local LIMIT = 1000

local file_process
local file_generation = 0

local excluded = {
  ".git",
  "node_modules",
  ".next",
  "dist",
  "build",
  "coverage",
}

-- Process utilities

local function executable(name)
  if fn.executable(name) == 1 then
    return true
  end

  vim.notify(
    name .. " is not installed",
    vim.log.levels.ERROR
  )

  return false
end

local function report_error(result)
  local message = vim.trim(result.stderr or "")

  if message == "" then
    message = "Search failed with exit code " .. result.code
  end

  vim.notify(message, vim.log.levels.ERROR)
end

local function run(command, directory, callback)
  local ok, process = pcall(vim.system, command, {
    cwd = directory,
    text = false,
  }, function(result)
    vim.schedule(function()
      callback(result)
    end)
  end)

  if not ok then
    vim.notify(tostring(process), vim.log.levels.ERROR)
    return nil
  end

  return process
end

local function cancel(process)
  if process and not process:is_closing() then
    pcall(function()
      process:kill(15)
    end)
  end
end

local function split_output(output, separator)
  return vim.split(output or "", separator, {
    plain = true,
    trimempty = true,
  })
end

local function open_file(filename)
  vim.cmd.edit(fn.fnameescape(filename))
end

-- Search commands

local function file_command()
  local command = {
    "fd",
    "--type", "f",
    "--hidden",
    "--color", "never",
    "--print0",
  }

  for _, directory in ipairs(excluded) do
    vim.list_extend(command, {
      "--exclude",
      directory,
    })
  end

  return command
end

local function grep_command(query)
  local command = {
    "rg",
    "--json",
    "--ignore-case",
    "--fixed-strings",
    "--hidden",
    "--max-columns", "500",
  }

  for _, directory in ipairs(excluded) do
    vim.list_extend(command, {
      "--glob",
      "!" .. directory,
    })
  end

  vim.list_extend(command, {
    "--",
    query,
    ".",
  })

  return command
end

-- Find files

function M.files()
  if not executable("fd") then
    return
  end

  local directory = fn.getcwd()

  file_generation = file_generation + 1
  local current = file_generation

  cancel(file_process)

  file_process = run(file_command(), directory, function(result)
    if current ~= file_generation then
      return
    end

    file_process = nil

    if result.code ~= 0 then
      report_error(result)
      return
    end

    local items = {}

    for _, filename in ipairs(
      split_output(result.stdout, "\0")
    ) do
      items[#items + 1] = {
        label = filename:gsub("^%./", ""):gsub("\n", "\\n"),
        icon_path = filename,
        value = vim.fs.joinpath(directory, filename),
      }
    end

    picker.open({
      title = "Find Files",
      items = items,
      on_select = open_file,
    })
  end)
end

-- Find buffers

function M.buffers()
  local items = {}

  for _, buf in ipairs(api.nvim_list_bufs()) do
    if buffer.is_file_buffer(buf) then
      local path = api.nvim_buf_get_name(buf)
      local name = path

      name = name == ""
        and "[No Name]"
        or fn.fnamemodify(name, ":~:.")

      if vim.bo[buf].modified then
        name = name .. " [+]"
      end

      items[#items + 1] = {
        label = string.format("%d  %s", buf, name),
        icon_path = path,
        value = buf,
      }
    end
  end

  picker.open({
    title = "Find Buffers",
    items = items,

    on_select = function(buf)
      if api.nvim_buf_is_valid(buf) then
        api.nvim_set_current_buf(buf)
      end
    end,
  })
end

-- Parse ripgrep JSON output

local function parse_grep(output, directory)
  local items = {}

  for _, line in ipairs(split_output(output, "\n")) do
    local ok, entry = pcall(vim.json.decode, line)

    if ok and entry.type == "match" then
      local data = entry.data
      local filename = data.path.text
      local content = data.lines.text
      local match = data.submatches[1]

      if filename and content and match then
        filename = filename:gsub("^%./", "")
        content = content:gsub("[\r\n]+$", "")

        local prefix = string.format(
          "%s:%d:%d: ",
          filename:gsub("\n", "\\n"),
          data.line_number,
          match.start + 1
        )

        local label = prefix .. content
        local positions = {}

        for _, submatch in ipairs(data.submatches) do
          local start_byte = #prefix + submatch.start
          local end_byte = #prefix + submatch["end"]

          local first = fn.strchars(
            label:sub(1, start_byte)
          )

          local last = fn.strchars(
            label:sub(1, end_byte)
          )

          for pos = first, last - 1 do
            positions[#positions + 1] = pos
          end
        end

        items[#items + 1] = {
          label = label,
          icon_path = filename,
          positions = positions,

          value = {
            filename = vim.fs.joinpath(directory, filename),
            line = data.line_number,
            col = match.start,
            text = content,
          },
        }

        if #items >= LIMIT then
          break
        end
      end
    end
  end

  return items
end

-- Live grep

function M.grep()
  if not executable("rg") then
    return
  end

  local directory = fn.getcwd()
  local process
  local generation = 0

  local function reset_search()
    generation = generation + 1

    cancel(process)
    process = nil
  end

  picker.open({
    title = "Live Grep",
    live = true,

    on_change = reset_search,
    on_close = reset_search,

    on_export = function(results)
      local items = {}

      for _, item in ipairs(results) do
        items[#items + 1] = {
          filename = item.filename,
          lnum = item.line,
          col = item.col + 1,
          text = item.text or "",
        }
      end

      quickfix.set("Live Grep Results", items, {
        source = "native-finder",
        engine = "ripgrep",
      })
    end,

    search = function(query, callback)
      reset_search()

      local current = generation

      if query == "" then
        callback({})
        return
      end

      process = run(
        grep_command(query),
        directory,
        function(result)
          if current ~= generation then
            return
          end

          process = nil

          if result.code == 1 then
            callback({})
            return
          end

          if result.code ~= 0 then
            report_error(result)
            callback({})
            return
          end

          callback(parse_grep(result.stdout, directory))
        end
      )

      if not process then
        callback({})
      end
    end,

    on_select = function(item)
      open_file(item.filename)

      local line = math.min(
        item.line,
        api.nvim_buf_line_count(0)
      )

      local text = api.nvim_buf_get_lines(
        0, line - 1, line, false
      )[1] or ""

      api.nvim_win_set_cursor(0, {
        line,
        math.min(item.col, #text),
      })

      vim.cmd("normal! zz")
    end,
  })
end

-- Find help

function M.help()
  local items = {}

  for _, tag in ipairs(fn.getcompletion("", "help")) do
    items[#items + 1] = {
      label = tag,
      value = tag,
    }
  end

  picker.open({
    title = "Find Help",
    items = items,

    on_select = function(tag)
      vim.cmd.help(fn.fnameescape(tag))
    end,
  })
end

-- Native findfunc integration

function M.findfunc(pattern, _)
  if fn.executable("fd") ~= 1 then
    return {}
  end

  local ok, result = pcall(function()
    return vim.system(file_command(), {
      cwd = fn.getcwd(),
      text = false,
    }):wait(3000)
  end)

  if not ok or result.code ~= 0 then
    return {}
  end

  local files = split_output(result.stdout, "\0")

  if pattern == "" then
    return files
  end

  return fn.matchfuzzy(files, pattern)
end

vim.o.findfunc = "v:lua.require'core.finder'.findfunc"

-- Keymaps

map("n", "<leader>ff", M.files, {
  desc = "Find files",
})

map("n", "<leader>fg", M.grep, {
  desc = "Live grep",
})

map("n", "<leader>fb", M.buffers, {
  desc = "Find buffers",
})

map("n", "<leader>fh", M.help, {
  desc = "Find help",
})

return M
