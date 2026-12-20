---
name: hyprland-lua
description: Use whenever reading or writing Hyprland configuration in Lua (hyprland.lua, hl.* calls, binds, window rules, monitors, autostart). Hyprland 0.55+ replaced hyprlang with Lua; this prevents hyprlang syntax and invented hl.* functions.
---

# Hyprland Lua config (0.55+)

Config lives in `~/.config/hypr/hyprland.lua`. Hyprlang is deprecated. Everything goes through the global `hl` table.

## Cheat sheet (verified against the 0.55 wiki / hl.* reference)
```lua
hl.config({ general = { gaps_in = 5 }, misc = { disable_hyprland_logo = true } })
hl.env("XCURSOR_SIZE", "24")
hl.monitor({ output = "eDP-1", ... })              -- `output` is required; calls are cumulative
hl.curve("easeOut", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.0} } })
hl.animation({ leaf = "windows", enabled = true, speed = 7, ... })
hl.bind("SUPER+Q", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER+F", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER+left", hl.dsp.focus({ direction = "left" }))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.define_submap("resize", function() ... end)     -- binds inside are scoped to the submap
hl.window_rule({ match = { class = "..." }, float = true })
hl.workspace_rule({ ... })   hl.layer_rule({ ... })   hl.device({ ... })
hl.gesture({ ... })          hl.permission("REGEX", "TYPE", "ACTION")
hl.exec_cmd("cmd")                                  -- runs on every reload
hl.on("hyprland.start", function() hl.exec_cmd("waybar") end)   -- replaces exec-once
```
`hl.dsp.*` return closures; they do not run anything until passed to `hl.bind()` or `hl.dispatch()`.

## Hyprlang -> Lua translation
| hyprlang | Lua |
|---|---|
| `exec-once = x` | `hl.on("hyprland.start", function() hl.exec_cmd("x") end)` |
| `exec = x` | `hl.exec_cmd("x")` |
| `bind = SUPER, Q, killactive` | `hl.bind("SUPER+Q", hl.dsp....)` (modifiers joined with `+`, no comma-separated fields) |
| `bezier = ...` | `hl.curve(...)` |
| `windowrulev2 = ...` | `hl.window_rule({ match = {...}, ... })` |
| `source = file` | `require("file")` |

## Rules
1. Never write hyprlang syntax in `.lua`.
2. Do not guess dispatcher names or option keys. If it is not above, look it up (wiki.hypr.land 0.55+, or the community hl.* reference at alejandrominaya.github.io/hyprland-lua-docs, which says it is AI-generated, so confirm against the wiki) or ask.
3. Use `require()` for modules; errors are isolated per file.
4. Error classes: Lua syntax errors block reload; runtime errors abort the current file; wrong types passed to `hl.*` pop an error but continue.

## Validate
- `luac -p file.lua` (syntax only)
- `hyprctl reload && hyprctl configerrors` (live compositor's own verdict)
- `scripts/verify-hypr.sh` (does both, plus `Hyprland --verify-config` when available)
