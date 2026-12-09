local apps = require("apps")
local S = apps.scripts

local mod = "SUPER"
local function k(keys) return mod .. " + " .. keys end
local function bind(keys, dsp, desc, opts)
    opts = opts or {}
    opts.description = desc
    return hl.bind(keys, dsp, opts)
end
local exec = hl.dsp.exec_cmd
local locked     = { locked = true }
local locked_rep = { locked = true, repeating = true }

-----------------
---- Apps -------
-----------------
bind(k("C"),             exec(apps.terminal),    "Terminal")
bind(k("RETURN"),        exec(apps.terminal),    "Terminal")
bind(k("E"),             exec(apps.fileManager), "File manager")
bind(k("B"),             exec(apps.browser),     "Browser")
bind(k("SPACE"),         exec(apps.launcher),    "App launcher")
bind(k("SHIFT + SPACE"), exec(apps.runner),      "Run command")
bind(k("TAB"),           exec(apps.windows),     "Window switcher")
bind(k("V"),             exec(S .. "/clipboard.sh"), "Clipboard history")
bind(k("SLASH"),         exec(S .. "/keybinds.sh"),  "Show this cheatsheet")
bind(k("SHIFT + Escape"), function()
    -- First press launches btop (a window rule sends it to special:monitor);
    -- after that the key just shows/hides it.
    if #hl.get_windows({ class = "btop" }) == 0 then
        hl.dispatch(exec(apps.sysmon))
    end
    hl.dispatch(hl.dsp.workspace.toggle_special("monitor"))
end, "System monitor scratchpad (btop)")
bind(k("R"),             exec(os.getenv("HOME") .. "/.config/waybar/scripts/launch.sh"), "Restart waybar")
bind(k("N"),             exec("swaync-client -t -sw"), "Notification centre")

-----------------
---- Session ----
-----------------
bind(k("L"),           exec(apps.lock),  "Lock screen")
bind(k("SHIFT + M"),   hl.dsp.exit(),    "Exit Hyprland")
bind(k("CTRL + R"),    hl.dsp.reload_config(), "Reload config")

-----------------
---- Windows ----
-----------------
bind(k("Q"),           hl.dsp.window.close(),                         "Close window")
bind(k("F"),           hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Fullscreen")
bind(k("M"),           hl.dsp.window.fullscreen({ mode = "maximized" }),  "Maximise (keep bar/gaps)")
bind(k("T"),           hl.dsp.window.float({ action = "toggle" }),    "Toggle floating")
bind(k("P"),           hl.dsp.window.pseudo(),                        "Pseudo-tile")
bind(k("J"),           hl.dsp.layout("togglesplit"),                  "Toggle split direction")
bind(k("SHIFT + P"),   hl.dsp.window.pin(),                           "Pin floating window")
bind(k("CTRL + C"),    hl.dsp.window.center(),                        "Centre floating window")

-- Groups (tabbed windows)
bind(k("G"),           hl.dsp.group.toggle(),         "Toggle group (tabs)")
bind(k("ALT + TAB"),   hl.dsp.group.next(),           "Next tab in group")
bind(k("SHIFT + G"),   hl.dsp.window.move({ out_of_group = true }), "Pop window out of group")

-- Focus / move / resize with arrows (vim keys live in the resize submap,
-- since SUPER+J/L are already togglesplit/lock)
local dirs = {
    { key = "left",  rx = -40, ry = 0 },
    { key = "right", rx = 40,  ry = 0 },
    { key = "up",    rx = 0,   ry = -40 },
    { key = "down",  rx = 0,   ry = 40 },
}
for _, d in ipairs(dirs) do
    bind(k(d.key),              hl.dsp.focus({ direction = d.key }),       "Focus " .. d.key)
    bind(k("SHIFT + " .. d.key), hl.dsp.window.move({ direction = d.key }), "Move window " .. d.key)
    bind(k("CTRL + " .. d.key),
        hl.dsp.window.resize({ x = d.rx, y = d.ry, relative = true }),
        "Resize " .. d.key, { repeating = true })
end

-- Resize mode: SUPER+ALT+R, then arrows/hjkl, Escape or Return to leave
hl.define_submap("resize", function()
    local step = 30
    for key, delta in pairs({
        left = { -step, 0 }, right = { step, 0 }, up = { 0, -step }, down = { 0, step },
        h    = { -step, 0 }, l     = { step, 0 }, k  = { 0, -step }, j    = { 0, step },
    }) do
        hl.bind(key, hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), { repeating = true })
    end
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("return", hl.dsp.submap("reset"))
end)
bind(k("ALT + R"), hl.dsp.submap("resize"), "Resize mode (Esc to exit)")

-- Mouse
hl.bind(k("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(k("mouse:273"), hl.dsp.window.resize(), { mouse = true })

--------------------
---- Workspaces ----
--------------------
for i = 1, 10 do
    local key = i % 10
    bind(k(key),               hl.dsp.focus({ workspace = i }),       "Go to workspace " .. i)
    bind(k("SHIFT + " .. key), hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
    bind(k("ALT + " .. key),   hl.dsp.window.move({ workspace = i, follow = false }),
        "Send window to workspace " .. i .. " silently")
end

bind(k("bracketright"), hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(k("bracketleft"),  hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
hl.bind(k("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(k("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad
bind(k("S"),         hl.dsp.workspace.toggle_special("scratch"),          "Toggle scratchpad")
bind(k("SHIFT + S"), hl.dsp.window.move({ workspace = "special:scratch" }), "Move window to scratchpad")

-----------------------
---- Screenshots ------
-----------------------
bind("PRINT",            exec(S .. "/screenshot.sh region"),  "Screenshot region -> clipboard + file")
bind("SHIFT + PRINT",    exec(S .. "/screenshot.sh screen"),  "Screenshot screen")
bind(k("SHIFT + PRINT"), exec(S .. "/screenshot.sh edit"),    "Screenshot region -> swappy editor")
bind(k("SHIFT + C"),     exec("hyprpicker -a"),               "Colour picker")

-----------------------
---- Media / HW -------
-----------------------
bind("XF86AudioRaiseVolume",  exec(S .. "/osd.sh volume up"),     "Volume up",   locked_rep)
bind("XF86AudioLowerVolume",  exec(S .. "/osd.sh volume down"),   "Volume down", locked_rep)
bind("XF86AudioMute",         exec(S .. "/osd.sh volume mute"),   "Mute",        locked)
bind("XF86AudioMicMute",      exec(S .. "/osd.sh mic mute"),      "Mic mute",    locked)
bind("XF86MonBrightnessUp",   exec(S .. "/osd.sh brightness up"),   "Brightness up",   locked_rep)
bind("XF86MonBrightnessDown", exec(S .. "/osd.sh brightness down"), "Brightness down", locked_rep)

bind("XF86AudioPlay",  exec("playerctl play-pause"), "Play/pause", locked)
bind("XF86AudioPause", exec("playerctl play-pause"), "Play/pause", locked)
bind("XF86AudioNext",  exec("playerctl next"),       "Next track", locked)
bind("XF86AudioPrev",  exec("playerctl previous"),   "Previous track", locked)
