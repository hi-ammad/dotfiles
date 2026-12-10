-- ========================================
-- GLASS LAYER RULES
-- ========================================

local glass_layers = {
    { name = "waybar", namespace = "^waybar$" },
    { name = "quick-terminal", namespace = "^mine-terminal$" },
    { name = "rofi", namespace = "^rofi$" },
    { name = "notification-center", namespace = "^swaync-control-center$" },
    { name = "notification-popup", namespace = "^swaync-notification-window$" },
}

for _, layer in ipairs(glass_layers) do
    hl.layer_rule({
        name = layer.name,
        match = {
            namespace = layer.namespace,
        },
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.0,
    })
end

-- ========================================
-- LIBREWOLF
-- ========================================

hl.window_rule({
    name = "librewolf-glass",
    match = {
        class = "^librewolf$",
    },
    no_blur = false,
    opacity = "0.85 override 0.90 override 1.0 override",
})
