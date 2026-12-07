# rogawa/.dotfiles

ドットファイルたちを一括管理するためのリポジトリだよ  
完全に個人用だよ  

`./install.sh` を実行すると、`~/.config/` 以下に symlink を張るよ  

以下、各ツールが依存している外部ツールやセットアップ方法について記載するよ  

---

# 依存外部ツールの一括インストール

`./install_dependencies.sh` で、このリポジトリの設定が使う外部ツールをまとめてインストールできるよ。

```sh
./install_dependencies.sh             # 依存ツールをインストール
./install_dependencies.sh --check     # 導入済みか確認だけする
./install_dependencies.sh --dry-run   # 実行内容を表示するだけ
./install_dependencies.sh --no-desktop  # Hyprland/waybarなどのデスクトップ環境ツールを除外
./install_dependencies.sh --no-optional # tldr/rbenvなどの任意ツールを除外
```

- Arch Linux: `pacman` とAURヘルパー（無ければ `yay-bin` をビルド）を使う
- Ubuntu/Debian: `apt` と公式インストーラ（Neovim/Herdr/OpenCode/Deno/Nerd Font）を使う
- リポジトリに無いパッケージは警告してスキップするので、環境によって全部は入らないことがあるよ
- DiscordのWebhook URLだけは秘密情報なので、スクリプトでは設定しない（手動で設定する）

### 手動で必要なもの

| もの | 用途 |
|---|---|
| **Discord Webhook URL** | Herdrの完了通知。`herdr plugin config-dir dotfiles.agent-discord-notify` 配下の `.env` に設定 |
| **Bizin Gothic NF**（任意） | `fontconfig` の等幅フォント第一候補。`~/.local/share/fonts` に手動配置 |
| **Ubuntuの追加リポジトリ**（任意） | Ghostty / Google Chrome / Vicinae など、aptに無いものは別途リポジトリ追加が必要 |

---

# 共通

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **git** | 設定の取得、zsh/Herdrプラグインのclone |
| **curl** / **wget** | 公式インストーラ、プラグイン取得 |
| **unzip** / **tar** | Nerd FontやNeovimの展開 |
| **Nerd Font** (JetBrainsMono Nerd Font) | イカしたアイコンを表示 |
| **Noto Sans/Serif CJK JP** | 日本語表示 |
| **Noto Color Emoji** | 絵文字表示 |
| **Bizin Gothic NF**（任意） | 等幅フォントの第一候補 |

---

# Zsh

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **zsh** | シェル本体 |
| **git** | `zsh/helpers.zsh` がプラグインを初回cloneするため |
| **zoxide** | ディレクトリ移動補完 |
| **fzf** | ファジーファインダ。履歴検索, fzf-tab など |
| **eza** | ls をかっこよくする |
| **bat** / **batcat** | cat の代替。fzf のプレビューをかっこよくする |
| **fd** / **fdfind** | find の代替 |
| **ripgrep** (rg) | grep の代替 |

## あると嬉しい外部ツール

| ツール | 用途 |
|---|---|
| **tldr** | コマンドヘルプ。なくても man が出るよ |
| **rbenv** | Ruby バージョン表示。なくても何もしないよ |


## zsh初期セットアップ
1. zshインストール  
2. /etc/zsh/zshenvを編集してコンフィグパスを変更  
3. /.config/zshにzshの設定ファイル(シンボリックリンク)を配置  
4. zsh起動  

```bash /etc/zsh/zshenv
# 手順2で編集する内容
# パス設定
if [[ -z "$PATH" || "$PATH" == "/bin:/usr/bin" ]]
then
	export PATH="/usr/local/bin:/usr/bin:/bin:/usr/games"
fi

# zsh設定のルート設定
if [[ -z "$XDG_CONFIG_HOME" ]]
then
    export XDG_CONFIG_HOME="$HOME/.config"
fi

if [[ -d "$XDG_CONFIG_HOME/zsh" ]]
then
    export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
fi
```

---

# Neovim

## バージョン

| **Neovim 0.12+** | `vim.pack` などの新APIを使う |

## 必須外部ツール

| 要件 | 備考 |
|---|---|
| **git / curl / wget / unzip** | `vim.pack` のプラグイン取得、Masonのツール取得 |
| **tree-sitter-cli** | Nvim 0.12+ で Treesitter パーサインストールに必要 |
| **rust, cargo** | rust-analyzer, rustfmt |
| **npm / Node.js** | mason-lspconfig, prettier, markdownlint |
| **deno** | markdownのwebプレビュー(toppair/peek)に必要 |
| **make + C compiler** | telescope-fzf-native などのビルドに必要 |
| **Python + pip** | pylsp, black |
| **imagemagick** | 画像表示 |
| **JDK** | JavaのLSP（jdtls）に必要 |
| **ripgrep / fd** | Telescopeの検索高速化（zshと共通） |

## 言語設定したいときやること

lang配下のファイルたちを編集する。  

- lsp.lua  
lsp設定追加する。  
設定項目ない場合もserver_optsに対象lsp名のプロパティ追加しないとenable()が実行されないので注意。  

- format.lua  
フォーマッタ設定する。  

- highlight.lua  
treesitterの言語パーサインストールしてなかったらする  
filetypeのautocmdに対象ファイルタイプ追加する。  
  
それ以外にも追加設定必要な場合は言語個別でファイルを作って設定する 。
例: rust(rustaceanivm), typescript(typescript-tools)  

---

# Tmux

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **tmux** | 本体 |
| **git** | Catppuccinテーマの手動cloneに使用 |
| **wl-clipboard** | Linuxでクリップボードコピーする場合 |

> `tmux/keybind.conf` のコピーは `pbcopy`（macOS向け）になっているよ。  
> Linuxでは `wl-copy` に読み替える必要がある。

---

# Ghostty

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **ghostty** | ターミナル本体 |

---

# OpenCode

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **opencode** | 本体（公式インストーラで導入） |

---

# Kitty

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **kitty** | ターミナル本体 |

---

# Herdr

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **herdr** | 本体（公式インストーラで導入） |
| **Node.js 18+** | `agent-discord-notify` プラグインの実行 |
| **git / curl** | プラグインの取得 |
| **lazygit** | Herdrのキーバインドから起動 |
| **Discord**（サービス） | 完了通知のWebhook。URLは手動設定 |

Herdrプラグインは `herdr/plugins.list` と `herdr/install-plugins.sh` で管理しているよ。  
DiscordのWebhook URLは `herdr plugin config-dir dotfiles.agent-discord-notify` 配下の `.env` に置く（git管理外）。

---

# Hyprland (Arch)

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **hyprland** | コンポジタ本体 |
| **hyprpaper** | 壁紙 |
| **hyprlock** | ロック画面 |
| **hypridle** | アイドル管理 |
| **hyprshutdown** | シャットダウンメニュー |
| **waybar** | ステータスバー |
| **wlogout** | ログアウトメニュー |
| **swaync** | 通知デーモン・通知センター |
| **thunar** | ファイルマネージャ |
| **ghostty** | ターミナル |
| **google-chrome-stable** | ブラウザ |
| **vicinae** | ランチャー |
| **fcitx5 / fcitx5-mozc** | 日本語入力 |
| **fcitx5-gtk / fcitx5-qt / fcitx5-configtool** | 入力メソッドの各ツールキット対応と設定 |
| **grim / slurp** | スクリーンショット |
| **wl-clipboard** | クリップボード（`wl-copy`） |
| **zenity / GTK4 / python-gobject** | スクリーンショットの保存ダイアログ |
| **brightnessctl** | 画面輝度調整 |
| **playerctl** | メディアキー・再生情報 |
| **pipewire / wireplumber** | 音声（`wpctl`） |
| **NetworkManager** | ネットワーク（`nmcli` / `nmtui`） |
| **bluez / bluetui** | Bluetooth |
| **bottom** | システムモニタ（`btm`） |
| **zscroll** | waybarの再生中テロップ |
| **libcanberra** | 通知音（`canberra-gtk-play`） |
| **libnotify** | デスクトップ通知（`notify-send`） |
| **xdg-desktop-portal-hyprland** | スクリーンショット等のポータル |
| **fastfetch** | シェル起動時のシステム情報表示 |

AUR: `google-chrome`, `vicinae-bin`, `wlogout`, `zscroll-git`

---

# waybar / wlogout / swaync (Arch)

## waybar

| ツール | 用途 |
|---|---|
| **NetworkManager** | ネットワークモジュール（クリックで `nmtui`） |
| **bluez / bluetui** | Bluetoothモジュール（クリックで `bluetui`） |
| **brightnessctl** | 輝度モジュール |
| **playerctl** | メディアモジュール |
| **pipewire / wireplumber** | 音量モジュール（`wpctl`） |
| **bottom** | CPU/メモリクリックで `btm` |
| **ghostty** | `btm` / `nmtui` / `bluetui` の起動先 |
| **wlogout** | 電源ボタン |
| **zscroll** | 再生中テロップ |
| **libcanberra** | 通知音 |

## wlogout

| ツール | 用途 |
|---|---|
| **wlogout** | メニュー本体 |
| **hyprlock** | ロック |
| **systemctl** | サスペンド / ハイバネート / 再起動 / シャットダウン |

## swaync

| ツール | 用途 |
|---|---|
| **swaync** | 通知デーモン・通知センター本体 |
| **libnotify** | `notify-send` からの通知受け取り |

---

# fastfetch

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **fastfetch** | システム情報の表示 |

---

# fontconfig

## 必要外部ツール

| ツール | 用途 |
|---|---|
| **fontconfig** | フォント設定本体（`fc-cache` / `fc-list`） |
| **Noto Sans/Serif CJK JP** | 日本語フォント |
| **Noto Color Emoji** | 絵文字フォント |
| **JetBrainsMono Nerd Font** | 等幅・アイコン用 |
| **Bizin Gothic NF**（任意） | 等幅フォントの第一候補。手動配置 |

フォントを追加したら `fc-cache -f` でキャッシュを更新するよ。
