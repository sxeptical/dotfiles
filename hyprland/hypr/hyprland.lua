-- Hyprland config (Lua, Hyprland >= 0.57)
-- Entry point: loads modules from ./conf in order. Machine-specific tweaks
-- go in ./local.lua (gitignored, optional; see local.lua.example).

-- Resolve this file's directory so require() works through the
-- ~/.config/hypr -> ~/dotfiles/hyprland/hypr symlink and with `Hyprland -c`.
local here = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$") or "."
package.path = here .. "/?.lua;" .. here .. "/conf/?.lua;" .. package.path

local modules = {
    "monitors",
    "env",
    "autostart",
    "look",
    "animations",
    "input",
    "layouts",
    "rules",
    "binds",
}

for _, name in ipairs(modules) do
    require(name)
end

-- Optional per-machine overrides. A missing file is fine; a broken one is
-- reported instead of silently ignored.
local f = io.open(here .. "/local.lua", "r")
if f then
    f:close()
    dofile(here .. "/local.lua")
end
