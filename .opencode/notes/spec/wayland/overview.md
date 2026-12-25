---
topic: overview
kind: spec
updated: 2026-12-25
commit: d6373ed
---

# wayland

## 現在の仕様

- Arch 専用の Wayland デスクトップ設定。`install.sh` の `install_arch` が `hypr`, `waybar`, `wlogout`, `swaync` を `~/.config/` へ symlink する。ログイン画面の `greetd/` だけは symlink 対象外で、`sudo ./greetd/install.sh` で `/etc/greetd` に配置する。
- `hypr/hyprland.lua` が Hyprland のエントリポイント。`require("core.autostart")`, `core.looks`, `core.input`, `core.keybind` を読み込み、モニタ設定（`hl.monitor` で output 空・preferred・auto）、環境変数、`misc`、ウィンドウルールを定義する。
  - 環境変数: `XCURSOR_SIZE=24`, `HYPRCURSOR_SIZE=24`、IM 系 4つ（`GTK_IM_MODULE=fcitx`, `QT_IM_MODULE=fcitx`, `XMODIFIERS=@im=fcitx`, `SDL_IM_MODULE=fcitx`）。IM 系は Hyprland の子プロセスにしか効かないため、`environment.d/90-im.conf` にも同じ値を設定する。
  - ウィンドウルール: maximize 要求を抑制、XWayland のドラッグ修正、krita の透過無効、hyprland-run をフロート配置、スクショ保存ダイアログ（class `com.rogawa.ScreenshotSaveDialog`）を中央 860x680 フロート。
- `hypr/core/programs.lua`: `terminal = "ghostty"`, `fileManager = "thunar"`, `menu = "vicinae"`, `browser = "google-chrome-stable"`。`keybind.lua` がこのテーブルを参照する。
- `hypr/core/autostart.lua`: `hyprland.start` で `hyprpaper`, `fcitx5 -d`, `vicinae server`, `waybar`, `hypridle`, `hyprsunset` を起動する。`hyprlock` は自動起動しない（ログイン画面は ReGreet、ロックは hypridle / 手動）。
- `hypr/core/looks.lua`: layout `dwindle`、`gaps_in=2` / `gaps_out=0`、`border_size=0`、アクティブボーダーはグラデーション `rgba(cc33ff99)`/`rgba(cc33ff77)` angle 20、非アクティブ `rgba(7733aa44)`、`rounding=8`、`active_opacity=0.9` / `inactive_opacity=0.7`、shadow・blur 有効、アニメーションは `easeOutQuint` などのベジェと `easy` スプリング。`dwindle.preserve_split=true`, `master.new_status="master"`, `scrolling.fullscreen_on_one_column=true`。
- `hypr/core/input.lua`: `kb_layout="us"`、`repeat_delay=200`、`follow_mouse=1`、touchpad `natural_scroll=true`、3本指横スワイプでワークスペース移動（`hl.gesture`）。
- `hypr/core/keybind.lua`（mainMod は SUPER）:
  - ウィンドウ操作: `SUPER+C` 閉じる、`SUPER+F` フルスクリーン、`SUPER+V` フロート切替、`SUPER+d` 分割方向切替、`ALT+Tab` 次ウィンドウ、`SUPER+h/j/k/l` フォーカス、`SUPER+SHIFT+h/j/k/l` 移動、`SUPER+mouse:272` ドラッグ移動、`SUPER+CTRL+矢印` リサイズ（repeating）。
  - アプリ: `SUPER+Return` terminal、`SUPER+E` fileManager、`SUPER+Space` menu toggle、`SUPER+B` browser、`SUPER+CTRL+Return` で workspace 2 に terminal と workspace 1 にブラウザ（Apple Music）。
  - ワークスペース: `SUPER+Left/Right` で ±1、`SUPER+1..0` でアクティブウィンドウを workspace 1..10 へ移動、`SUPER+S` で special workspace `magic` をトグル、`SUPER+SHIFT+S` で special へ移動、`SUPER+ホイール` で e+1 / e-1。
  - メディア/輝度: `XF86Audio*` は `wpctl` / `playerctl`、`XF86MonBrightness*` は `brightnessctl -e4 -n2 set 5%±`。
  - その他: `SUPER+M` 終了（`hyprshutdown` があればそれ、無ければ `hyprctl dispatch 'hl.dsp.exit()'`）、`Print` で `screenshot.sh quick`、`SUPER+Print` で `screenshot.sh`（モード選択）、`SUPER+R` で waybar 再起動、`SUPER+X` で wlogout 開閉、`SUPER+N` で `swaync-client -t`、`SUPER+ALT+L` で `hyprlock`。
- `hypr/hyprpaper.conf`: 壁紙 `bg_images/ramu_chan.png` を全モニターに `fit_mode = cover` で表示、`splash = false`。
- `hypr/hypridle.conf`: `lock_cmd = pidof hyprlock || hyprlock`、`before_sleep_cmd = loginctl lock-session`、`after_sleep_cmd = hyprctl dispatch dpms on`。タイムアウト listener（5分ロック/5分30秒DPMS/30分サスペンド）はコメントアウトしたサンプル。
- `hypr/hyprlock.conf`: 背景は `bg_images/ramu_chan.png` を blur 付きで表示、入力フィールド（`$font = Bizin Gothic NF`、check_color は紫）、円形画像、時刻 64px、日付 30px。
- `hypr/scripts/screenshot.sh`: モード（ウィンドウ/画面/範囲選択）を `vicinae dmenu` で選び、`grim` + `slurp` で撮影して `~/ScreenShots` に保存、`wl-copy` でクリップボードへコピーし `notify-send` する。引数 `quick` は全画面を即保存。保存先は GTK4 ダイアログ `screenshot-save-dialog.py`（class `com.rogawa.ScreenshotSaveDialog`、プレビュー付き）、GTK4 が無ければ `zenity`。ウィンドウモードは `hyprctl monitors/clients -j` から表示中ウィンドウの矩形を計算して `slurp -r` で選択。
- `hypr/scripts/hyprsunset.sh`: `hyprsunset` の IPC ソケット（`$XDG_RUNTIME_DIR/hypr/<sig>/.hyprsunset.sock`）へ python3 で接続し、`get` で現在温度（失敗時 6500）、`set <K>` で 1000〜20000 にクランプして設定する。swaync のスライダーから呼ばれる。
- `environment.d/90-im.conf`: fcitx5 用に `GTK_IM_MODULE` / `QT_IM_MODULE` / `XMODIFIERS` / `SDL_IM_MODULE` を設定する（systemd/D-Bus 起動のポータル等に届けるため）。
- `greetd/`: greetd + ReGreet のログイン画面。`config.toml` は `vt = 1`、`default_session` で `dbus-run-session cage -s -mlast -d -- regreet`（user `greeter`）、`regreet.toml` は壁紙 `/etc/greetd/background.png`・フォント `Bizin Gothic NF 14`・テーマ Adwaita・挨拶文・時計、`regreet.css` は hyprlock 風の CSS。`install.sh` は root かつ pacman 必須で、`greetd-regreet` と `cage` を導入し、`greeter` を `video`/`render` に追加、既存設定を `*.bak.<timestamp>` にバックアップ、設定と壁紙を `/etc/greetd` へ、Bizin Gothic NF を `/usr/local/share/fonts` へコピーし、`systemctl enable greetd` する。
- `waybar/config.jsonc`: `layer: "bottom"`、`margin: "0px 0px 1px 0px"`。左に `hyprland/workspaces`、`group/audio`（pulseaudio + pulseaudio/slider）、`group/media`（custom の prev/next/play/now-playing）。中央に `group/system`（clock, tray）。右に `group/resources`（cpu, memory）、`group/connections`（network, bluetooth）、`group/powers`（battery, custom/power）。CPU/メモリクリックで `ghostty +new-window -e btm`、network クリックで `nmtui`、bluetooth クリックで `bluetui`、power クリックで `wlogout`。
- `waybar/custom/media/media_now_playing.sh`: `zscroll -l 35 --delay 0.3 --update-check true` で `playerctl metadata` の再生中テロップを表示。`media_play.sh`: `playerctl metadata status` を見て再生中/停止/未再生のアイコンを出す。
- `waybar/style.css`: 「Minimal Cyber」テーマ（`@define-color` で暗いガラス + シアンの枠、フォント Bizin Gothic NF / JetBrainsMono Nerd Font Propo 15px、グループは `border-radius: 18px`）。
- `wlogout/layout`: hibernate(`h`, `systemctl hibernate`), shutdown(`s`, `systemctl poweroff`), reboot(`r`, `systemctl reboot`), logout(`e`, `hyprctl dispatch 'hl.dsp.exit()'`), suspend(`u`, `systemctl suspend`), lock(`l`, `hyprlock`) の6ボタン。`wlogout/style.css` は Catppuccin Mocha + パープルのアクセント。
- `swaync/config.json`: 通知は右上（`positionX: "right"`, `positionY: "top"`）、コントロールセンターは 400x640、タイムアウト 8/4/0秒、通知グループ化有効、`scripts` で `critical-sound` と `im-sound`（Discord/Slack/TelegramDesktop/Signal/Element を `canberra-gtk-play`）、`notification-visibility` で低優先度を transient、Chrome を muted。ウィジェットは `menubar#quick`（Wi-Fi/Bluetooth/DND トグル）、`backlight`（`intel_backlight`）、`slider#sunset`（1000〜6500K、`hyprsunset.sh` の getter/setter）、`calendar`, `mpris`, `notifications`, `title`。`swaync/style.css` は Catppuccin Mocha ベース。
- `fastfetch/config.jsonc`: `logo.txt` をロゴに使い、title, separator, os, host, kernel, uptime, packages, shell, display, de, wm, wmtheme, theme, icons, font, cursor, terminal, terminalfont, cpu, gpu, memory, swap, disk, localip, battery, poweradapter, locale, break, colors を表示する。`.zshrc` 末尾で `fastfetch` があれば起動する。
- 依存外部ツール（`README.md`）: hyprland, hyprpaper, hyprlock, hypridle, hyprshutdown, waybar, wlogout, swaync, thunar, ghostty, google-chrome-stable, vicinae, fcitx5 / fcitx5-mozc, grim / slurp, wl-clipboard, zenity / GTK4 / python-gobject, brightnessctl, playerctl, pipewire / wireplumber, NetworkManager, bluez / bluetui, bottom, zscroll, libcanberra, libnotify, xdg-desktop-portal-hyprland, fastfetch。AUR: `google-chrome`, `vicinae-bin`, `wlogout`, `zscroll-git`。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: `README.md` の Tmux 節は「keybind のコピーは pbcopy」と書いているが、現在は `tmux/core.conf` の `if-shell` で `wl-copy` を優先する実装になっている。`greetd/README.md` にある通り、ログイン画面が壊れた場合は `Ctrl+Alt+F2` で TTY へ移動し `config.toml.bak.*` を戻して `systemctl restart greetd` で復旧する。
