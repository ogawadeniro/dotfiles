---
topic: overview
kind: spec
updated: 2026-12-25
commit: 6959dd4
---

# zsh

## 現在の仕様

- 設定ディレクトリは `~/.config/zsh`（`install.sh` が `zsh/` を symlink）。`ZDOTDIR` は `/etc/zsh/zshenv` で `XDG_CONFIG_HOME/zsh` に設定する（`README.md` に設定例あり）。
- `zsh/.zshenv`: XDG 各ディレクトリ（`XDG_CONFIG_HOME`, `XDG_CACHE_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`）、`EDITOR`/`VISUAL=nvim`、`typeset -U path PATH` で PATH 重複排除、`$HOME/.local/bin` と `$HOME/.opencode/bin` を PATH に追加。秘密情報は `$HOME/work/scripts/*_env.sh` を存在する分だけ source する。
- プラグイン管理は `zsh/helpers.zsh`。`ZPLUGINDIR="${ZDOTDIR}/plugins"`（`.gitignore` 対象）。
  - `_zplugin_load <owner> <repo>`: 未インストールなら `git clone --depth=1` し、`<repo>.plugin.zsh` を source する。
  - `_zplugin_load_part <owner> <repo> <path>`: `--filter=blob:none --sparse` で必要なサブディレクトリだけ取得し、`basename <path>` の名前で配置して source する（oh-my-zsh の git 用）。
  - `zplugin_update`: `plugins/` 各ディレクトリで `git pull --ff-only` を手動実行用に提供。
- `zsh/.zshrc` の読み込み順:
  1. `helpers.zsh`
  2. `bat`/`batcat` と `fd`/`fdfind` のコマンド名判定（`CMD_BAT`, `CMD_FD`）、`BAT_THEME='Catppuccin Mocha'`、ページャ設定（`PAGER=less`, `LESS`, `MANPAGER` は bat があれば設定）、`SUDO_EDITOR`/`SYSTEMD_EDITOR=nvim`
  3. `options.zsh`
  4. history 設定（`HISTFILE="${XDG_STATE_HOME}/zsh/history"`, 100000件）
  5. `eval "$(zoxide init zsh)"` と `chpwd_recent_dirs` / `cdr`（`chpwd_recent_dirs` を `chpwd` フックに登録）
  6. `aliases.zsh`
  7. `bindings.zsh`
  8. `prompt.zsh`
  9. プラグイン: `_zplugin_load jeffreytse zsh-vi-mode`、`_zplugin_load zsh-users zsh-history-substring-search`
  10. `completions.zsh`（zsh-completions 読み込み → compinit → autosuggestions）
  11. `_zplugin_load_part ohmyzsh ohmyzsh plugins/git`
  12. `fzf-keybind.zsh`
  13. `fzf-tab.zsh`
  14. `_zplugin_load zdharma-continuum fast-syntax-highlighting`
  15. 環境変数: `SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"`（未設定時）、`GPG_TTY=$(tty)`（端末があるときのみ）、`$HOME/.local/bin/env`（存在する場合）
  16. nvm の遅延読み込み（`NVM_DIR="$HOME/.config/nvm"`、`nvm`/`node`/`npm`/`npx` の初回呼び出しで `$NVM_DIR/nvm.sh` を source する関数でラップ）
  17. `$HOME/.deno/env`（存在する場合）を source、`fastfetch` があれば実行
- zsh-vi-mode は fzf-tab より前に読み込む。`fzf-tab` の読み込みは `zsh/fzf-tab.zsh` 内（`_zplugin_load aloxaf fzf-tab`）。キーバインドは `zsh/bindings.zsh` の `zvm_after_init` で再設定し、`^r`=fzf-select-history、`^b`=fzf-cdr、`^[[A`/`^[[B`=history-substring-search、`^X^E`=edit-command-line。
- `zsh/fzf-tab.zsh` の注意点: `fzf-flags` は1行にまとめて書く（複数行指定は後勝ちで上書きされる）。`zstyle ':completion:*' menu no` が必須。`descriptions` の format は `'[%d]'` で、エスケープシーケンスを使うと fzf-tab が無視する。`use-fzf-default-opts yes`、`switch-group '<' '>'`、`git-checkout` はソート無効。
- `zsh/options.zsh`: history 系オプション群、`AUTOCD`、`NOBEEP`、`NUMERIC_GLOB_SORT`、`KEYTIMEOUT=1`、`AUTO_PUSHD`/`PUSHD_IGNORE_DUPS`/`PUSHD_SILENT`、`GLOB_DOTS`（隠しファイル補完）。
- `zsh/completions.zsh`: `compinit` より前に `_zplugin_load zsh-users zsh-completions` と `fpath=("${ZDOTDIR}/completions" $fpath)` を行う。zcompdump は `${XDG_CACHE_HOME}/zsh/zcompdump-${ZSH_VERSION}` に置き、24時間以内なら `compinit -C` で起動短縮。`matcher-list` で大文字小文字無視、`completer _complete _approximate`、`file-patterns '%p(D) %p'`、`ignored-patterns '.git' 'node_modules'`、`compdef eza=ls`。`ZSH_AUTOSUGGEST_STRATEGY=(history completion)`、`ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'` を設定してから `_zplugin_load zsh-users zsh-autosuggestions`。
- `zsh/fzf-keybind.zsh`: `fzf --zsh` を source（Arch では examples 配下が無いため）、`FZF_DEFAULT_COMMAND` に fd を使う、`FZF_DEFAULT_OPTS`（Catppuccin Mocha 配色・`--height 40%`）、`FZF_CTRL_T_OPTS`（bat プレビュー）、`FZF_ALT_C_OPTS`（eza プレビュー）。`fzf-select-history` と `fzf-cdr` を `zle -N` で登録。
- `zsh/prompt.zsh`: oh-my-zsh 非依存の Pure zsh + `vcs_info`。`prompt_header`、`virtualenv_info`（Conda / VirtualEnv）、`box_name`（`~/.box-name` でホスト名エイリアス）、`prompt_char`、`clock_info`、`git_clean`、`git_ahead_behind`（`↑`/`↓`）。`precmd` フックに `vcs_info` を登録し、`PROMPT` は2行、`RPROMPT` に時計。
- `zsh/aliases.zsh`: `ls`/`ll`/`la`/`tree` は eza、`list` は `/usr/bin/ls -lh --color=auto`、`fd`→`fdfind` と `bat`→`batcat` のエイリアス（それぞれ `fdfind` / `batcat` が存在するとき）、`rm="trash-put"` と `rmv=/usr/bin/rm`、git 系（`ga`, `gc`, `gssb`, `gbn`, `glgo`）、`vim=nvim`、`grep`/`diff` の色付き、`df -h`、`dot="cd ${HOME}/.dotfiles && nvim"`。
- 依存コマンド: zsh, git, zoxide, fzf, eza, bat/batcat, fd/fdfind, ripgrep。任意: tldr, rbenv。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: zsh-vi-mode を fzf-tab より前に置いているのは、vi-mode の deferred init がキーバインドを上書きするため。その上で `zvm_after_init` で再設定している。
