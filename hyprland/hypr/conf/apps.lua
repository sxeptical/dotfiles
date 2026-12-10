-- Preferred programs. Every launcher command in binds.lua reads from here.
-- Resolve scripts relative to this repo, not ~/.config/hypr, so the
-- config also works when loaded with `Hyprland -c <path>` before linking.
local root    = debug.getinfo(1, "S").source:match("^@(.*)/conf/[^/]*$") or (os.getenv("HOME") .. "/.config/hypr")
local scripts = root .. "/scripts"

return {
    terminal    = "kitty",
    fileManager = "dolphin",
    browser     = "firefox",
    launcher    = os.getenv("HOME") .. "/.config/rofi/launchers/type-4/launcher.sh",
    runner      = "rofi -show run",
    windows     = "rofi -show window",
    audio       = "pavucontrol",
    sysmon      = "kitty --class btop -e btop",
    lock        = "pidof hyprlock || hyprlock",
    scripts     = scripts,
    root        = root,
}
