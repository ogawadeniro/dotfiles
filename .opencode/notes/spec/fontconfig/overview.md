---
topic: overview
kind: spec
updated: 2026-12-25
commit: d6373ed
---

# fontconfig

## 現在の仕様

- `fontconfig/fonts.conf` は `install.sh` の `install_common` で `~/.config/fontconfig/fonts.conf` へ symlink される。
- `fonts.conf` は `<match target="pattern">` と `mode="prepend"` / `binding="strong"` で3つの汎用ファミリーに優先フォントを挿入する:
  - `sans-serif` → `Noto Sans CJK JP`, `Noto Color Emoji`, `sans-serif`
  - `serif` → `Noto Serif CJK JP`, `Noto Color Emoji`, `serif`
  - `monospace` → `Bizin Gothic NF`, `JetBrainsMono Nerd Font Propo`, `Noto Color Emoji`, `monospace`
- 依存外部ツール（`README.md`）: fontconfig, Noto Sans/Serif CJK JP, Noto Color Emoji, JetBrainsMono Nerd Font、任意で Bizin Gothic NF（`~/.local/share/fonts` に手動配置）。
- フォントを追加したら `fc-cache -f` でキャッシュを更新する。`greetd/install.sh` も ReGreet 用に Bizin Gothic NF を `/usr/local/share/fonts` へコピーして `fc-cache -f` を実行する。
