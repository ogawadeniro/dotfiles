---
topic: overview
kind: spec
updated: 2026-12-25
commit: d6373ed
---

# ghostty-kitty

## 現在の仕様

- Ghostty（`ghostty/config.ghostty`, `~/.config/ghostty` へ symlink）:
  - 起動コマンド `command = /bin/zsh`、ウィンドウサイズ `window-width = 231` / `window-height = 56`、パディング 0、`window-decoration = none`。
  - 背景透過 `background-opacity = 0.90`、テーマ `theme = Material Ocean`、前景色 `foreground = #cdd7f4`。
  - フォント `"Bizin Gothic NF, JetBrainsMono Nerd Font Mono"`、サイズ `13`。
  - `mouse-hide-while-typing = true`、`clipboard-read = allow`、`clipboard-write = allow`。
  - カーソルシェーダ `custom-shader = shaders/cursor_warp.glsl`（`ghostty/shaders/cursor_warp.glsl`）。
- Kitty（`kitty/kitty.conf`, `~/.config/kitty` へ symlink）:
  - `include current-theme.conf`（Catppuccin-Mocha テーマ、`kitty/current-theme.conf`）。
  - `clipboard_control write-clipboard read-clipboard write-primary read-primary`。
  - カーソル残像 `cursor_trail 80`、`cursor_trail_decay 0.1 0.2`。
  - `kitty.conf` は kitty のデフォルト設定テンプレート大半がコメントアウトされた状態で、有効行は上記のみ。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: 以前の `AGENTS.md` は Ghostty を「Catppuccin Mocha, フォント 11, 212x47」と書いていたが、現在の `config.ghostty` は Material Ocean テーマ・フォント13・231x56・透過 0.90 になっている。
