local t = require("theme")

hl.config({
    general = {
        gaps_in     = t.gaps_in,
        gaps_out    = t.gaps_out,
        border_size = t.border,

        col = {
            active_border   = { colors = { t.rgba("mauve"), t.rgba("blue"), t.rgba("teal") }, angle = 45 },
            inactive_border = t.rgba("surface1", 0.6),
        },

        resize_on_border        = true, -- grab edges to resize floats
        extend_border_grab_area = 12,
        hover_icon_on_border    = true,
        allow_tearing           = true, -- only takes effect via the `immediate` rule (games)
        layout                  = "dwindle",

        snap = {
            enabled     = true,
            window_gap  = 8,
            monitor_gap = 12,
        },
    },

    decoration = {
        rounding       = t.rounding,
        rounding_power = 3, -- squircle-ish corners

        active_opacity   = 1.0,
        inactive_opacity = 0.94,
        dim_special      = 0.35, -- darken the workspace behind a scratchpad

        shadow = {
            enabled        = true,
            range          = 18,
            render_power   = 3,
            offset         = "0 4",
            color          = t.rgba("crust", 0.55),
            color_inactive = t.rgba("crust", 0.30),
        },

        blur = {
            enabled           = true,
            size              = 6,
            passes            = 3,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
            noise             = 0.02,
            contrast          = 1.0,
            brightness        = 0.9,
            vibrancy          = 0.2,
            special           = true,
            popups            = true,
        },
    },

    group = {
        col = {
            border_active          = t.rgba("peach"),
            border_inactive        = t.rgba("surface1", 0.6),
            border_locked_active   = t.rgba("red"),
            border_locked_inactive = t.rgba("surface1", 0.6),
        },
        groupbar = {
            font_family      = t.font,
            font_size        = 11,
            height           = 18,
            gradients        = true,
            rounding         = 6,
            indicator_height = 0,
            text_color       = t.rgba("crust"),
            col = {
                active          = t.rgba("peach", 0.9),
                inactive        = t.rgba("surface1", 0.9),
                locked_active   = t.rgba("red", 0.9),
                locked_inactive = t.rgba("surface0", 0.9),
            },
        },
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = t.rgba("crust"),

        focus_on_activate     = true,
        enable_swallow        = true, -- terminal hides while a GUI it launched is open
        swallow_regex         = "^(kitty)$",
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms  = true,
        allow_session_lock_restore = true,
    },

    cursor = {
        hide_on_key_press = true,
        inactive_timeout  = 5,
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})
