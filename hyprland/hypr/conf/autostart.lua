-- Runs once per session. Wrapping in hyprland.start means reloading the
-- config (or `Hyprland --verify-config`) never spawns duplicate daemons.
local function try(cmd)
    -- Only launch tools that are actually installed, so a fresh machine
    -- doesn't fail half the autostart list.
    local bin = cmd:match("^(%S+)")
    hl.exec_cmd("command -v " .. bin .. " >/dev/null && " .. cmd)
end

hl.on("hyprland.start", function()
    -- Session plumbing: portals and systemd user units need these vars
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")

    -- Auth agent and keyring
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    try("gnome-keyring-daemon --start --components=secrets")

    -- Wallpaper, bar, notifications, idle
    try("hyprpaper")
    try("waybar")
    hl.exec_cmd("command -v swaync >/dev/null && swaync || (command -v dunst >/dev/null && dunst)")
    try("hypridle")

    -- Clipboard history (text + images) for SUPER+V
    try("wl-paste --type text --watch cliphist store")
    try("wl-paste --type image --watch cliphist store")
end)
