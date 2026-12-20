-- ==============================================================================
-- Standalone Hyprland Entry Point (Lua)
-- Loaded natively by Hyprland 0.55+ without legacy hyprlang parser or lua-lgi
-- ==============================================================================

-- Load oma defaults
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/oma/omarchy.lua")

-- Load defaults from ~/.config/hypr/defaults/
dofile(os.getenv("HOME") .. "/.config/hypr/defaults/autostart.lua")
dofile(os.getenv("HOME") .. "/.config/hypr/defaults/looknfeel.lua")
dofile(os.getenv("HOME") .. "/.config/hypr/defaults/input.lua")

-- Load user personal configuration overrides
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/monitors.lua")
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/input.lua")
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/bindings.lua")
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/looknfeel.lua")
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/autostart.lua")

print("Standalone Hyprland Lua configuration loaded successfully.")
