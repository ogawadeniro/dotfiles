---
topic: overview
kind: spec
updated: 2026-12-25
commit: 6959dd4
---

# project

## 現在の仕様

- リポジトリは rogawa 個人用の dotfiles（zsh, nvim, tmux, ghostty, kitty, fastfetch, fontconfig, git, opencode, herdr, hypr, waybar, wlogout, swaync, greetd, environment.d）を一括管理する。`README.md` に各ツールの依存外部ツールと手動セットアップ手順がある。
- インストール用スクリプトは `install.sh` と `install_dependencies.sh` の2本。
- `install.sh` の `create_link <target> <link>`: 既存の実体があれば `<link>_bk` へバックアップし、`_bk` が既にある場合は警告を表示してそのリンクの作成をスキップし、続行する（バックアップの移動に失敗した場合と symlink 作成に失敗した場合は `exit 1`）。
  - `install_common` が作るリンク（`$HOME/.dotfiles/<dir>` → `$HOME/.config/<dir>`）: `ghostty`, `kitty`, `zsh`, `nvim`, `tmux`, `herdr`, `fontconfig`, `opencode`, `fastfetch`, `environment.d`。ファイルは `git/.gitconfig` → `~/.gitconfig`、`git/.git_commit_template` → `~/.git_commit_template`。
  - `/etc/os-release` の `ID` で分岐し、`arch` のときだけ `install_arch` が `waybar`, `hypr`, `wlogout`, `swaync` のリンクを追加する。`ubuntu` の `install_ubuntu` は空。
  - `greetd/` は symlink 対象外で、`greetd/install.sh` を `sudo` で実行して `/etc/greetd` に配置する。
- `install_dependencies.sh`: Arch（`pacman` + AUR ヘルパー `yay`/`paru`、無ければ `yay-bin` をビルド）と Ubuntu/Debian（`apt` + 公式インストーラ）に対応する。オプションは `--check` / `--dry-run` / `--no-desktop` / `--no-optional` / `-y|--yes` / `-h|--help`。Neovim は 0.12.0 以上、Node は 18 以上を要求する。`install_herdr_plugins` で Herdr プラグインも導入する。
- トップレベルのディレクトリ構成:
  - `zsh/`, `nvim/`, `tmux/`, `ghostty/`, `kitty/`, `fastfetch/`, `fontconfig/`, `git/`, `opencode/` — 共通コンポーネント
  - `herdr/` — Herdr 設定とプラグイン管理。`herdr/config.toml`, `herdr/plugins.list`, `herdr/install-plugins.sh`
  - `hypr/`, `waybar/`, `wlogout/`, `swaync/` — Wayland デスクトップ（Arch 専用）
  - `greetd/` — greetd + ReGreet ログイン画面（Arch 専用、`sudo ./greetd/install.sh`）
  - `environment.d/90-im.conf` — fcitx5 の入力メソッド環境変数
  - `install.sh`, `install_dependencies.sh`, `README.md`, `AGENTS.md`, `.gitignore`
- `.gitignore` は実行時生成物を除外する: `tmux/plugins`, `zsh/plugins`, `zsh/.zcompdump`, `zsh/.chpwd-recent-dirs`, `opencode/node_modules`, `opencode/package.json`, `opencode/package-lock.json`, `opencode/service.json`, `herdr/*.log`, `herdr/*.sock*`, `herdr/.plugins.lock`, `herdr/session.json`, `herdr/session-snapshots/`, `herdr/plugins.json`, `herdr/plugins/.locks/`, `herdr/plugins/github-installations/`, `herdr/plugins/config/dotfiles.agent-discord-notify/.env`, `opencode/plugins/herdr-agent-state.js`, `opencode/herdr-tui-session.js`, `opencode/herdr-opencode/`, `opencode/tui.jsonc`, `TODO.md`。
- `opencode/AGENTS.md` はグローバルエージェントルールを置くファイルで、`install.sh` が `~/.config/opencode` へ symlink する。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: 以前の `AGENTS.md` はインストール方法を `ubuntu_install.sh` / `arch_install.sh` と書いていたが、それらのスクリプトは存在せず、現在は配布物・OS 判別を `install.sh` に統合している。
