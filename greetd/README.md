# greetd + ReGreet

Hyprlandのログイン画面をReGreetにするための設定。

## 構成

- `config.toml` — greetdの設定。Cage上でReGreetを起動する
- `regreet.toml` — 壁紙・フォント・時計などの見た目
- `regreet.css` — Hyprlock寄せのCSS
- `install.sh` — パッケージ導入と `/etc/greetd` への配置

## インストール

```sh
sudo ./greetd/install.sh
sudo reboot
```

`install.sh` は以下を行う。

- `greetd-regreet` と `cage` の導入
- `greeter` ユーザーを `video` / `render` グループへ追加
- `/etc/greetd` の既存設定をバックアップ
- 壁紙を `/etc/greetd/background.png` にコピー
- Bizin Gothic NFを `/usr/local/share/fonts` にコピー
- `greetd` をenable

## ログイン後のロック

ログインはReGreet、画面ロックは`hyprlock`が担当する。  
`hypr/core/autostart.lua` では `hyprlock` を起動せず、`hypridle` を起動する。

## 失敗したとき

`cage -s` を有効にしているので、ログイン画面が壊れたら `Ctrl+Alt+F2` でTTYへ移動できる。  
`/etc/greetd/config.toml.bak.*` を戻して `systemctl restart greetd` で復旧する。
