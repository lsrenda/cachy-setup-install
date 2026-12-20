# Missing configuration and Omarchy references

## Step 1: Missing items from omarchy_defaults.lua / Omarchy references

### 1. Missing bindings, rules, env vars, autostart entries, animations, and monitor settings
- `omarchy_defaults.lua` does not exist in the repo; instead, `omarchy/oma/` contains the modular Lua defaults which are now placed under `hypr/.config/hypr/oma/`.
- The following items from `omarchy/oma/` or standard defaults need complete standalone verification or are referenced via `omarchy-*` binaries/paths:
  - `omarchy-launch-shell`, `omarchy-provision-first-run`, `omarchy-provision-next-boot`, `omarchy-browser-prewarm.service`
  - `omarchy-powerprofiles-init`, `omarchy-hyprland-software-rendering`, `omarchy-hyprland-monitor-watch`, `omarchy-drive-automount`
  - `omarchy-hook post-boot`, `omarchy-input-method`, `omarchy-dictation`, `omarchy-hw-aarch64-apple`, `omarchy-hw-nvidia`, `omarchy-hw-nvidia-display`
  - `omarchy-hw-nvidia-gsp`, `omarchy-hw-nvidia-without-gsp`, `omarchy-hyprland-workspace-layout-toggle`, `omarchy-theme-set`
  - `omarchy-dock`, `omarchy-emojis`, `omarchy-capture-screenshot`, `omarchy-capture-screenrecording`, `omarchy-capture-webcam-resize`
  - `omarchy-capture-text`, `omarchy-transcode`, `omarchy-reminder`, `omarchy-notification-time`, `omarchy-notification-battery`
  - `omarchy-notification-weather`, `omarchy-agent`, `omarchy-audio-output-volume`, `omarchy-brightness-display`, `omarchy-brightness-keyboard`
  - `omarchy-device-touchpad`, `omarchy-audio-output-switch`, `omarchy-audio-source-switch`, `omarchy-system-lid-close`, `omarchy-system-lid-open`
  - `omarchy-system-lock`, `omarchy-launch-terminal`, `omarchy-launch-webapp`, `omarchy-launch-or-focus-webapp`, `omarchy-launch-or-focus`

### 2. Remaining Omarchy references outside omarchy_defaults (file and line)
- `hypr/.config/hypr/oma/bootstrap.lua:7`: `"omarchy.current.theme"`
- `hypr/.config/hypr/oma/bootstrap.lua:37`: `.. (os.getenv("OMARCHY_PATH") or "/usr/share/omarchy")`
- `hypr/.config/hypr/oma/apps.lua:17`: `"omarchy-shell"`
- `hypr/.config/hypr/oma/bindings.lua:4`: `require_all.files(paths.omarchy_path .. "/default/hypr/bindings", "default.hypr.bindings")`
- `hypr/.config/hypr/oma/gestures.lua:16`: `hl.dispatch(hl.dsp.global("omarchy:menu.root"))`
- `hypr/.config/hypr/oma/autostart.lua:6-14`: Various `omarchy-*` binary calls.
- `hypr/.config/hypr/oma/disabled-input-device.lua:10`: `paths.home .. "/.local/state/omarchy/toggles/hypr/"`
- `hypr/.config/hypr/oma/envs.lua:5,28`: `OMARCHY_PATH`
- `hypr/.config/hypr/oma/dictation-backend.lua:4,12`: `omarchy` paths and commands.
- `hypr/.config/hypr/oma/wide-gamut.lua:41`: `omarchy-hw-aarch64-apple`
- `hypr/.config/hypr/oma/nvidia.lua:3-6`: `omarchy-hw-nvidia*`
- `hypr/.config/hypr/oma/omarchy.lua:12,22,34`: `omarchy_default_bindings`, `omarchy_default_gestures`, theme modules.
- `hypr/.config/hypr/oma/workspace-layouts.lua:9,17`: `omarchy/workspace-layouts`
- `hypr/.config/hypr/oma/paths.lua:21`: `omarchy_path`
- `hypr/.config/hypr/oma/apps/1password.lua`, `battlenet.lua`, `bitwarden.lua`, `browser.lua`, `captive-portal.lua`, `davinci-resolve.lua`, `game-vibes.lua`, `games.lua`, `geforce.lua`, `hermes.lua`, `inkscape.lua`, `jetbrains.lua`, `localsend.lua`, `moonlight.lua`, `omarchy-shell.lua`, `pip.lua`, `retroarch.lua`, `screenshot-selection.lua`, `steam.lua`, `system.lua`, `telegram.lua`, `terminals.lua`, `webcam-overlay.lua`
- `hypr/.config/hypr/oma/bindings/applications.lua`, `clipboard.lua`, `dictation.lua`, `input-method.lua`, `jis.lua`, `media.lua`, `tiling.lua`, `utilities.lua`, `regions/global.lua`
- `hypr/.config/hypr/oma/helpers.lua`, `keyboard.lua`, `monitor-settings.lua`, `monitor-workspaces.lua`, `monitors.lua`, `pop.lua`, `qconsole.lua`, `require_all.lua`, `require_optional.lua`, `software-rendering.lua`, `toggles.lua`, `wide-gamut.lua`, `windows.lua`, `workspace-modes.lua`
