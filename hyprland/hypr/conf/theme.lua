-- Catppuccin Mocha, shared by every module so borders, groupbars and
-- shadows match waybar's colours/catpuccin.css.
local M = {}

M.palette = {
    rosewater = "f5e0dc", flamingo = "f2cdcd", pink   = "f5c2e7",
    mauve     = "cba6f7", red      = "f38ba8", maroon = "eba0ac",
    peach     = "fab387", yellow   = "f9e2af", green  = "a6e3a1",
    teal      = "94e2d5", sky      = "89dceb", sapphire = "74c7ec",
    blue      = "89b4fa", lavender = "b4befe",
    text      = "cdd6f4", subtext1 = "bac2de", overlay0 = "6c7086",
    surface2  = "585b70", surface1 = "45475a", surface0 = "313244",
    base      = "1e1e2e", mantle   = "181825", crust    = "11111b",
}

-- rgba(hex, alpha 0..1) -> "rgba(rrggbbaa)"
function M.rgba(name, alpha)
    local hex = M.palette[name] or name
    return string.format("rgba(%s%02x)", hex, math.floor((alpha or 1) * 255 + 0.5))
end

-- Sizing knobs in one place
M.gaps_in     = 4
M.gaps_out    = 10
M.border      = 2
M.rounding    = 12
M.font        = "JetBrainsMono Nerd Font"

return M
