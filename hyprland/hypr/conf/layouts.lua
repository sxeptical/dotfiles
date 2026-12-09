hl.config({
    dwindle = {
        preserve_split = true,
        smart_resizing = true,
        force_split    = 2, -- new window always goes right/bottom
        special_scale_factor = 0.9, -- scratchpad floats inset over the dimmed workspace
    },

    master = {
        new_status  = "master",
        mfact       = 0.55,
        orientation = "left",
        special_scale_factor = 0.9,
    },

    scrolling = {
        fullscreen_on_one_column = true,
        column_width             = 0.5,
        explicit_column_widths   = "0.33, 0.5, 0.67, 1.0",
    },
})

-- "Smart gaps": a lone tiled window gets a thin frame instead of floating
-- in a big margin; fullscreen-ish workspaces drop the border entirely.
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 6, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]s[false]",   gaps_out = 0, gaps_in = 0 })
