local t = require("theme")

-- Helper: one rule, many classes
local function for_classes(classes, rule)
    for _, cls in ipairs(classes) do
        local r = { match = { class = cls } }
        for k, v in pairs(rule) do r[k] = v end
        hl.window_rule(r)
    end
end

-- Ignore apps asking to be maximised; tiling decides
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

-- XWayland drag-and-drop ghost windows shouldn't steal focus
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Utilities float at a sensible size, centred
for_classes({
    "org.pulseaudio.pavucontrol", "pavucontrol", "com.saivert.pwvucontrol",
    "blueman-manager", "nm-connection-editor", "org.kde.kdeconnect.app",
    "nwg-look", "qt6ct", "kvantummanager", "xdg-desktop-portal-gtk",
}, { float = true, size = "(monitor_w*0.5) (monitor_h*0.6)", center = true })

-- File pickers and dialogs
for _, title in ipairs({
    "^(Open|Save)( (File|Folder|As))?.*$",
    "^(Select|Choose) .*$",
    "^File (Operation|Upload) Progress.*$",
    ".* Properties$",
}) do
    hl.window_rule({ match = { title = title }, float = true, center = true, size = "(monitor_w*0.55) (monitor_h*0.65)" })
end

-- Picture-in-picture: small, pinned, bottom-right
hl.window_rule({
    match = { title = "^(Picture[- ]in[- ][Pp]icture)$" },
    float = true, pin = true, keep_aspect_ratio = true,
    size  = "(monitor_w*0.25) (monitor_h*0.25)",
    move  = "(monitor_w*0.74) (monitor_h*0.72)",
})

-- btop launched with SUPER+SHIFT+Escape opens in its own scratchpad
hl.window_rule({ match = { class = "btop" }, workspace = "special:monitor" })

-- Don't let the screen sleep during fullscreen video or games
hl.window_rule({ match = { fullscreen = true }, idle_inhibit = "fullscreen" })

-- Games: tearing allowed, no transparency
for_classes({ "steam_app_.*", "gamescope", "Minecraft.*" }, { immediate = true, opaque = true })

-- Media/image apps should never be translucent
for_classes({ "mpv", "imv", "feh", "org.kde.gwenview", "swappy", "gimp", "krita" }, { opaque = true })

-- Floating windows get a slightly different border so they stand out
hl.window_rule({ match = { float = true }, border_color = t.rgba("peach") })

-- Layer surfaces: frosted bar and launcher, quiet screenshot selector
hl.layer_rule({ match = { namespace = "waybar" },        blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "rofi" },          blur = true, ignore_alpha = 0.3, animation = "popin 90%" })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ match = { namespace = "selection" },     no_anim = true }) -- slurp
hl.layer_rule({ match = { namespace = "hyprpicker" },    no_anim = true })
