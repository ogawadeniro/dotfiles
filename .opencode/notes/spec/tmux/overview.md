---
topic: overview
kind: spec
updated: 2026-12-25
commit: 6959dd4
---

# tmux

## 現在の仕様

- `tmux/tmux.conf` がエントリポイント。読み込み順は `tmux.conf` → `core.conf` → `keybind.conf` → `status.conf`（各自 `source -F "${HOME}/.config/tmux/...`）。`status.conf` が `palet.conf` を `source -F` で参照する。`window-style` / `window-active-style` は `bg=default`（透明）。
- プラグインマネージャ（TPM）や catppuccin プラグインは読み込んでいない。`tmux.conf` に catppuccin の手動 clone 手順がコメントとして残り、`@catppuccin 'mocha'` を設定しているが、色は `palet.conf` のカスタム変数（`@palet_*`）と `status.conf` の `set -gF` で完結している。
- `tmux/core.conf`: `default-shell "/usr/bin/zsh"`、`default-terminal "xterm-256color"` + `terminal-overrides ",xterm-256color:Tc"`、`mouse on`、`mode-keys vi`、`escape-time 10`、`focus-events on`、`pane-border-status top`、`pane-border-format "[#P]"`。コピーコマンドは `wl-copy` があれば `wl-copy`、無ければ `pbcopy` を `@copy_command` に設定（`if-shell`）。
- `tmux/keybind.conf`:
  - prefix は `C-j`、`unbind C-b`。`r` で設定再読み込み（`tmux.conf`）。
  - ペイン移動 `h/j/k/l`、リサイズ `←→↑↓`（1セル、リピート可）、配置変更 `H/J/K/L`（`swapp -s '{direction}'`）。
  - ペインプリセットは `prefix p` のキーテーブル `pane-preset` 経由で `e`=tiled, `h`=main-vertical, `j`=main-horizontal-mirrored, `k`=main-horizontal, `l`=main-vertical-mirrored。
  - 分割は `prefix V`（`split-window -h`）と `prefix S`（`split-window -v`）、どちらも `-c "#{pane_current_path}"`。
  - ウィンドウ移動 `prefix C-w`（`next-window`）。
  - コピーモードは `prefix y` で開始、`v` で選択開始、`y` で `copy-pipe-and-cancel "#{@copy_command}"`。
  - `prefix m`/`M` で別ウィンドウへ `move-pane -h`/`-v`（ウィンドウ番号入力）、`prefix R` で `select-layout -n`。
- `tmux/status.conf`: ステータスバーは上（`status-position top`）、更新間隔1秒。`status-left` は空で初期化し、`status-left` にセッション名（`#S`、prefix 中は `@palet_ng` 色）を追加。`window-status-current-format`/`window-status-format` を個別定義し、`status-right` に cwd・git ブランチ・`pane_current_command`・時刻 `%H:%M`。背景透過は有効化していない（コメントアウト）。
- `tmux/palet.conf`: `@palet_*` 変数で Catppuccin 系の色を定義（rosewater〜lavender、mono00〜07、blue00〜07、bg `#11111b`、fg `#cdd6f4`、severity 色 `info`/`ok`/`warn`/`ng`）、ペインボーダー色（`pane-active-border-style` = blue00、`pane-border-style` = blue07）。
- 依存: tmux, wl-clipboard（Linux の `wl-copy`、無ければ `pbcopy`）。`tmux.conf` にコメントで残る catppuccin の手動 clone 手順を使う場合のみ git が必要。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: 以前の `AGENTS.md` は「Catppuccin を手動 clone（TPM 不使用）」や分割 `V`/`H`、リサイズの `C-` 入替を書いていたが、現在の `keybind.conf` はプラグインを読み込まず、分割は `V`/`S`、配置変更は `H/J/K/L`、ペインプリセットは `prefix p` のキーテーブルになっている。
