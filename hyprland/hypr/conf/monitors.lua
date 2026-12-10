-- Generic fallback: any monitor at its preferred mode. Per-machine layouts
-- (e.g. disabling a broken laptop panel) belong in local.lua.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
