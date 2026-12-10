local mod = "SUPER"
local terminal = "ghostty"
local browser = "librewolf"
local scripts = "$HOME/.config/hypr/scripts/"

-- Monitor brightness
hl.bind(
    mod .. " + F7",
    hl.dsp.exec_cmd("ddcutil setvcp 10 - 5")
)

hl.bind(
    mod .. " + F8",
    hl.dsp.exec_cmd("ddcutil setvcp 10 + 5")
)

-- ==================================================
-- Applications
-- ==================================================

hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser))

-- Close active window
hl.bind(mod .. " + Q", hl.dsp.window.close())

-- ==================================================
-- Workspaces
-- ==================================================

for i = 1, 5 do
    hl.bind(
        mod .. " + " .. i,
        hl.dsp.focus({
            workspace = i,
        })
    )

    hl.bind(
        mod .. " + SHIFT + " .. i,
        hl.dsp.window.move({
            workspace = i,
        })
    )
end

-- Next workspace
hl.bind(
    mod .. " + N",
    hl.dsp.focus({
        workspace = "+1",
    })
)

-- Previous workspace
hl.bind(
    mod .. " + P",
    hl.dsp.focus({
        workspace = "-1",
    })
)

-- Move window to next workspace
hl.bind(
    mod .. " + SHIFT + N",
    hl.dsp.window.move({
        workspace = "+1",
        follow = true,
    })
)

-- Move window to previous workspace
hl.bind(
    mod .. " + SHIFT + P",
    hl.dsp.window.move({
        workspace = "-1",
        follow = true,
    })
)

-- ==================================================
-- Scrolling: Window Navigation
-- ==================================================

local directions = {
    H = "l",
    J = "d",
    K = "u",
    L = "r",
}

for key, direction in pairs(directions) do
    hl.bind(
        mod .. " + " .. key,
        hl.dsp.layout("focus " .. direction)
    )
end

-- ==================================================
-- Scrolling: Column Movement
-- ==================================================

-- Swap column left
hl.bind(
    mod .. " + SHIFT + H",
    hl.dsp.layout("swapcol l")
)

-- Swap column right
hl.bind(
    mod .. " + SHIFT + L",
    hl.dsp.layout("swapcol r")
)

-- Move window down
hl.bind(
    mod .. " + SHIFT + J",
    hl.dsp.window.move({
        direction = "d",
    })
)

-- Move window up
hl.bind(
    mod .. " + SHIFT + K",
    hl.dsp.window.move({
        direction = "u",
    })
)

-- ==================================================
-- Scrolling: Column Resizing
-- ==================================================

-- Previous configured width
hl.bind(
    mod .. " + CTRL + H",
    hl.dsp.layout("colresize -conf")
)

-- Next configured width
hl.bind(
    mod .. " + CTRL + L",
    hl.dsp.layout("colresize +conf")
)

-- Explicit column widths
local widths = {
    H = "0.333",
    J = "0.5",
    K = "0.667",
    L = "1.0",
}

for key, width in pairs(widths) do
    hl.bind(
        mod .. " + ALT + SHIFT + " .. key,
        hl.dsp.layout("colresize " .. width)
    )
end

-- Maximize column width
hl.bind(
    mod .. " + T",
    hl.dsp.layout("colresize 1.0")
)

-- Center focused column
hl.bind(
    mod .. " + Z",
    hl.dsp.layout("center")
)

-- Promote window to its own column
hl.bind(
    mod .. " + SHIFT + T",
    hl.dsp.layout("promote")
)

-- Scroll tape left
hl.bind(
    mod .. " + comma",
    hl.dsp.layout("move -col")
)

-- Scroll tape right
hl.bind(
    mod .. " + period",
    hl.dsp.layout("move +col")
)

-- ==================================================
-- Window Management
-- ==================================================

-- Toggle fullscreen
hl.bind(
    mod .. " + F",
    hl.dsp.window.fullscreen({
        mode = "fullscreen",
        action = "toggle",
    })
)

-- Toggle floating
hl.bind(
    mod .. " + V",
    hl.dsp.window.float({
        action = "toggle",
    })
)

-- ==================================================
-- Scratchpad
-- ==================================================

-- Toggle scratchpad
hl.bind(
    mod .. " + S",
    hl.dsp.workspace.toggle_special("scratchpad")
)

-- Move active window to scratchpad
hl.bind(
    mod .. " + SHIFT + S",
    hl.dsp.window.move({
        workspace = "special:scratchpad",
    })
)

-- ==================================================
-- Launchers
-- ==================================================

-- Application launcher
hl.bind(
    mod .. " + D",
    hl.dsp.exec_cmd("rofi -show drun")
)

-- Command launcher
hl.bind(
    mod .. " + R",
    hl.dsp.exec_cmd("rofi -show run")
)

-- ==================================================
-- Notifications
-- ==================================================

-- Toggle notification center
hl.bind(
    mod .. " + SHIFT + D",
    hl.dsp.exec_cmd("swaync-client -t")
)

-- Toggle Do Not Disturb
hl.bind(
    mod .. " + SHIFT + M",
    hl.dsp.exec_cmd("swaync-client -d")
)

-- ==================================================
-- Clipboard
-- ==================================================

hl.bind(
    mod .. " + C",
    hl.dsp.exec_cmd(scripts .. "clipboard.sh")
)

-- ==================================================
-- Screenshots
-- ==================================================

local screenshot = scripts .. "screenshot.sh"

-- Region screenshot
hl.bind(
    mod .. " + ALT + S",
    hl.dsp.exec_cmd(screenshot .. " region")
)

-- Fullscreen screenshot
hl.bind(
    mod .. " + ALT + F",
    hl.dsp.exec_cmd(screenshot .. " full")
)

-- Window screenshot
hl.bind(
    mod .. " + ALT + W",
    hl.dsp.exec_cmd(screenshot .. " window")
)

-- ==================================================
-- Power Menu
-- ==================================================

hl.bind(
    mod .. " + SHIFT + Escape",
    hl.dsp.exec_cmd(scripts .. "powermenu.sh")
)

-- Volume Up
hl.bind(
    mod .. " + ALT + K",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { repeating = true }
)

-- Volume Down
hl.bind(
    mod .. " + ALT + J",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { repeating = true }
)

-- Mute / Unmute
hl.bind(
    mod .. " + ALT + M",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
)

-- ==================================================
-- Ghostty: Global Quick Terminal
-- ==================================================

hl.bind("CTRL + SHIFT + B", function()
    local window = hl.get_active_window()

    if window and window.class == "com.mitchellh.ghostty" then
        return
    end

    hl.dispatch(hl.dsp.submap("ghostty"))
end, { non_consuming = true })

hl.define_submap("ghostty", function()
    hl.bind("comma", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.exec_cmd("ghostty +toggle-quick-terminal")
    end)

    hl.bind("N", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.exec_cmd("ghostty +new-window")
    end)

    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)
