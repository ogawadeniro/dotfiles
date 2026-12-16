# AGENTS.md — rogawa/.dotfiles

個人用 dotfiles (zsh, nvim, tmux, ghostty, opencode, hypr, waybar, kitty, fastfetch, wlogout, swaync, fontconfig, git)

## git ブランチの注意

`~/.config/*` の多くは `~/.dotfiles/*` への symlink なので、ブランチ切り替えは**ライブ設定の切り替え**になる。未マージの機能を残して別作業をするときは worktree を使う。

設定ファイルは `~/.dotfiles/` 以下を編集する。**`~/.config/` は触らない。**

## インストール

`./ubuntu_install.sh` (Ubuntu) / `./arch_install.sh` (Arch)

## Zsh

- `ZDOTDIR` = `~/.config/zsh/`（`/etc/zsh/zshenv` で設定）
- プラグイン管理は `zsh/helpers.zsh`: `_zplugin_load`（depth=1 clone + `repo.plugin.zsh` を source）、`_zplugin_load_part`（sparse checkout）。`zplugin_update` で `git pull --ff-only` 一括更新。`plugins/` は `.gitignore` 対象
- `.zshrc` 読み込み順: helpers → options → zoxide → aliases → bindings → prompt → **zsh-vi-mode** → ohmyzsh/git → history-substring-search → completions → **fzf-keybind** → **fzf-tab** → fast-syntax-highlighting
- **zsh-vi-mode は fzf-tab より前**（deferred init がキーバインドを上書きするため）。fzf-tab は `zsh/fzf-tab.zsh` で読み込み、`zvm_after_init` (`bindings.zsh`) でキーバインド再設定
- fzf-tab の `fzf-flags` は**1行にまとめる**（複数行だと後勝ちで上書き）。`zstyle ':completion:*' menu no` 必須
- 隠しファイル補完は `setopt GLOB_DOTS`（`options.zsh`、`file-patterns` だけでは `cd` に効かない）。除外は `ignored-patterns` (`completions.zsh`)
- 依存: zoxide, fzf, fd-find/fdfind, eza, bat/batcat（Ubuntu名は `.zshrc` の `CMD_BAT`/`CMD_FD` で設定）
- `.zshenv`: XDG 各 HOME, `EDITOR=nvim`, `PATH` 拡張。`dot` エイリアス = `nvim ~/.dotfiles`

## Neovim

- Pure Lua、lazy.nvim 不使用。`vim.pack` + `nvim-pack-lock.json`。`:PackUpdate` で更新 (`lua/core/pack.lua`)。自動ビルドされないプラグインは `build.sh`（peek, telescope-fzf-native, blink.cmp, LuaSnip）
- `init.lua` が `lua/{core,custom,plugins,lang}/` を自動 require（読み込み順もこの順）。ファイル追加だけでよい
- 言語追加: `lua/lang/{lsp,format,highlight}.lua` を編集し treesitter パーサを導入。**`lsp.lua` は `server_opts` にエントリ（空 `{}` でも）がないと `vim.lsp.enable()` が静かにスキップ**
- LSP キー（`g` 接頭辞）: `K` ホバー, `gf` 整形, `gd`/`gt` 定義/型, `gr`/`gi` 参照/実装, `gn` リネーム, `ga` アクション, `ge` 診断, `g]`/`g[` 次/前診断。`format_on_save = true`
- bufctl: ハイライトは extmark 方式（icon + devicon → priority 200, filename → Normal 100, term → `BufCtlTermName` #a6e3a1）。`▶`/``/`No Name`/`Term:` のみ matchadd。**`matchadd` の `\v[^\]/]+$` は行内に `]` `/` が無いと行全体にマッチし extmark より優先される**ので、devicon 色を出すなら当該 matchadd を消す。`winhighlight = Cursor:NormalFloat` + `cursorline`、閉じる時に `guicursor` 復元
- Leader `<Space>`。バッファ切替 `<Leader>h`/`<Leader>l`。Quickfix `<Leader>c{n,p,f,l}`。外部依存: treesitter-cli (nvim 0.12+)
- `custom/statusline.lua`: config → stat取得 → builder → dispatcher → 組立て の5層。config は `slcolors` → `opts` の2段。セパレータは `_render_sep`。dispatcher は `builders` テーブルでデータ駆動。component 追加は `UserSLOpt` + `SLComponentName` に追記 + stat関数 + builder

## Tmux

- Prefix `C-j`。ペイン移動 `hjkl`、`prefix m`/`M`（move-pane -h/-v、ウィンドウ番号入力）、リサイズ `prefix ←→↑↓`（1セル、C- で入替）、分割 `prefix V`/`H`、レイアウト巡回 `prefix R`、リロード `prefix r`
- コピーモード `prefix y`、`v` 選択、`y` コピー（macOS は pbcopy 要）
- 読み込み順: `tmux.conf` → `core.conf` → `keybind.conf` → `status.conf`
- Catppuccin は手動 clone (TPM 不使用): `git clone -b v2.3.0 https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin/tmux`（`~/.dotfiles/tmux/plugins/` 配下、`.gitignore` 対象）
- 色定義は `palet.conf`、`status.conf` が `source -F` で参照

## OpenCode

- `~/.dotfiles/opencode/` を編集（install スクリプトが `~/.config/opencode/` へ symlink）
- `opencode.jsonc`: `default_agent = "plan"`、日本語応答、shell は `rm -rf *` / `sudo *` のみ deny。`compaction` / `tool_output` でコンテキスト消費を抑制
- `cli.json`: TUI 設定（テーマ `catppuccin-macchiato`、leader `ctrl+x`、prompt.editor `<leader>e`）。`tui.jsonc` は herdr が生成するので編集しない（`.gitignore` 対象）
- herdr 連携: `herdr integration install opencode` が `plugins/herdr-agent-state.js`・`herdr-tui-session.js`・`herdr-opencode/`・`tui.jsonc` を生成（`.gitignore` 対象）。`herdr/install-plugins.sh` で再現
- npm 依存 `@opencode-ai/plugin`

## Ghostty / Kitty

- Ghostty: Catppuccin Mocha, フォント 11, 背景透過 0.91, 212x47, clipboard 読み書き許可, mouse-hide-while-typing
- Kitty: Catppuccin Mocha（`current-theme.conf` を include）, clipboard 読み書き許可, `cursor_trail` 有効

## Wayland Desktop (Arch 専用)

`hypr/` を編集（`~/.config/hypr/` へ symlink）。

- **Hyprland**: `hyprland.lua` がエントリポイント。`core/` を `require` で分割（autostart, looks, input, keybind, programs）
- **hyprlock.conf**: ロック画面 / **hyprpaper.conf**: 壁紙（`bg_images/ramu_chan.png`）
- その他: **waybar/** (`config.jsonc` + `style.css` + `custom/media/` 再生中表示スクリプト), **wlogout/** (`layout` にアクション定義), **swaync/** (`config.json` + `style.css`), **fastfetch/** (ヘッダ中心)

## Git / Fontconfig

- `git/` は `~/` 直下に symlink（install 未対応、手動）。`.gitconfig`: user.name/email。`.git_commit_template`: コミットテンプレート（Workspace 内なので権限不要で読める）
- `fonts.conf`: Noto Sans/Serif CJK JP, BIZ UD Gothic, JetBrainsMono Nerd Font Propo をフォールバック
