hl.config({

    general = {
        gaps_in = 2,
        gaps_out = 1,

        border_size = 1,

        col = {
      active_border = "rgba(565f89ff)",
      inactive_border = "rgba(292e42ff)",
        },

        resize_on_border = true,
        allow_tearing = false,
    },

    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "ctrl:nocaps",
        kb_rules = "",

        follow_mouse = 1,

        sensitivity = 0.8, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },

        repeat_rate = 40,
        repeat_delay = 300,

        accel_profile = "flat",
        natural_scroll = false,
    },
})
