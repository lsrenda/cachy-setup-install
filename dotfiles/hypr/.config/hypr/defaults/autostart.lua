-- Standalone Hyprland Autostart Configuration
-- Executed on Hyprland startup

hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user import-environment $(env | cut -d'=' -f 1)")
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  hl.exec_cmd("hypridle")
  hl.exec_cmd("mako")
  hl.exec_cmd("waybar")
  hl.exec_cmd("fcitx5 --disable notificationitem")

  -- Set wallpaper from themes directory if available
  local theme_bg = os.getenv("HOME") .. "/themes/current/background"
  local f = io.open(theme_bg, "r")
  if f then
    f:close()
    hl.exec_cmd("swaybg -i " .. theme_bg .. " -m fill")
  else
    hl.exec_cmd("swaybg -c 0x111111 -m solid_color")
  end

  hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

  -- Custom user autostart items
  hl.exec_cmd("swaync")
  hl.exec_cmd("hyprctl setcursor volantes_cursors 28")
  hl.exec_cmd("otd-daemon")
  hl.exec_cmd("spotify", { workspace = "special:scratchpadM silent" })
  hl.exec_cmd("kitty")
  hl.exec_cmd("mpd")
end)
