hl.config({
    decoration = {
        rounding = 0,

        active_opacity = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1.0,

        blur = {
            enabled = true,

            size = 8,
            passes = 3,

            new_optimizations = true,
            ignore_opacity = true,

            brightness = 1.0,
            contrast = 1.0,
            vibrancy = 0.15,
            vibrancy_darkness = 0.0,
            noise = 0.01,

            popups = true,
            popups_ignorealpha = 0.0,

            xray = false,
        },

        shadow = {
            enabled = true,
            range = 8,
            render_power = 3,
            color = "rgba(00000080)",
        },

        dim_inactive = false,
        dim_strength = 0.5,
    },
})
