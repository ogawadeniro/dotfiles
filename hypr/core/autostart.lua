-------------------
---- AUTOSTART ----
-------------------
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("vicinae server")
    hl.exec_cmd("waybar")
    -- ログインはReGreet。hyprlockはhypridle/手動ロックで起動する
    hl.exec_cmd("hypridle")
    -- 色温度調整デーモン(swayncのスライダーから操作する)
    hl.exec_cmd("hyprsunset")
end)
