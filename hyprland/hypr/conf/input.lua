hl.config({
    input = {
        kb_layout  = "us",
        kb_options = "caps:escape", -- Caps Lock acts as Escape

        repeat_delay = 250,
        repeat_rate  = 40,

        follow_mouse   = 1,
        sensitivity    = 0,
        accel_profile  = "flat",
        focus_on_close = 1, -- focus the window under the cursor after closing one

        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
            tap_to_click         = true,
            scroll_factor        = 0.6,
            clickfinger_behavior = true, -- 2-finger click = right click
        },
    },

    gestures = {
        workspace_swipe_distance       = 600,
        workspace_swipe_cancel_ratio   = 0.2,
        workspace_swipe_create_new     = true,
        workspace_swipe_direction_lock = true,
    },

    binds = {
        workspace_back_and_forth = true, -- SUPER+N twice jumps back
        allow_workspace_cycles   = true,
        scroll_event_delay       = 0,
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down", action = "special", workspace_name = "scratch" })

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})
