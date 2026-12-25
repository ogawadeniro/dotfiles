---
topic: overview
kind: spec
updated: 2026-12-25
commit: 6959dd4
---

# neovim

## 現在の仕様

- Pure Lua 設定。lazy.nvim は使わず、Neovim 0.12+ の `vim.pack` と `nvim/nvim-pack-lock.json` でプラグインを管理する。
- `nvim/init.lua` の `import_plugins(target, excludes)` が `stdpath("config")/lua/<target>/*.lua` をファイル名から `require` する。読み込み順は `core` → `custom` → `plugins` → `lang`。ファイルを追加するだけで有効になる。
- ユーザーコマンドは `nvim/lua/core/commands.lua`: `PackUpdate`（`vim.pack.update()`）、`PackClean`（非アクティブプラグインを確認付きで `vim.pack.del`）、`AddCwdRtp`（cwd を runtimepath に追加）。
- 自動ビルドが走らないプラグイン向けに `nvim/build.sh` があり、番号選択で peek（`deno task --quiet build:fast`）、telescope-fzf-native（`make`）、blink.cmp（`cargo build --release`）、LuaSnip（`make install_jsregexp`）をビルドする。`PackChanged` autocmd でも blink.cmp, peek.nvim, telescope-fzf-native, nvim-treesitter のビルド/更新処理を登録している。
- `nvim/lua/core/options.lua`: `number`/`relativenumber`/`cursorline`、`laststatus=3`、`cmdheight=0`、`scrolloff=3`、`switchbuf="useopen,uselast"`、インデントは4スペース（`expandtab`）、`swapfile=false`/`backup=false`、`undofile=true`（`stdpath("state")/undo`）、`encoding=utf-8`、`language ja_JP.utf8`、`ambiwidth=single`、`clipboard+=unnamedplus`、`mouse=""`、`listchars`/`fillchars`、`foldmethod=expr` で LSP の `foldexpr`/`foldtext`、`foldlevel=99`、`path+=**`、`termguicolors`、`shell=zsh`（あれば）、`require('vim._core.ui2').enable({})`。
- `nvim/lua/core/keymaps.lua`: leader はスペース。主なキー:
  - `<leader>s` 保存、`<leader>B` カーソル行の URL を既定ブラウザで開く（複数時は選択）、Markdown の Normal `<CR>` でカーソル下リンクを開く
  - ウィンドウリサイズ: `Ctrl-w` + 矢印、その後の矢印連打（1500ms のリサイズモード）、`Esc` で解除・検索ハイライト解除
  - 編集系: `<leader>/` コメントアウト、囲み文字ペアの自動補完、`<leader>;` ファイルタイプ別の行末文字列トグル（rust `;`, markdown 2スペース, css `;`, json/jsonc `,`）
  - 移動系: `g` 接頭辞のかな移動（`f`/`F` に `gf`/`gF`）、quickfix `<M-j>`/`<M-k>`/`<M-h>`/`<M-l>`（循環）、`<M-d>` で診断を quickfix へ、`]a`/`[a` で引数要素移動
  - バッファ操作: `<leader>r` 全バッファ再読込、`<Leader>l`/`<Leader>h` でバッファ切替（nolisted/terminal はスキップ、terminal や非listed ではブロック）、`<Leader>q` で `bdelete`
- `nvim/lua/core/autocmds.lua`: `InsertLeave` で `fcitx5-remote -c`（存在時）、`TextYankPost` で `IncSearch` ハイライト。
- `nvim/lua/core/treesitter.lua`: 引数要素ジャンプ（`]a`/`[a`）の実装。
- 言語設定は `nvim/lua/lang/`:
  - `lsp.lua`: `nvim-lspconfig` + `mason.nvim` + `mason-lspconfig.nvim` + `SchemaStore.nvim` を `vim.pack.add`。`mason-lspconfig` で複数 LSP を `ensure_installed`（`lua_ls`, `pylsp`, `clangd`, `jdtls`, `rust_analyzer`, `gopls`, `html`, `cssls`, `bashls`, `openscad_lsp`, `jsonls`, `lemminx`, `marksman`, `yamlls`, `tombi`, `neocmake`, `autotools_ls`, `dockerls`, `ansiblels`, `terraformls`, `sqls`）。`automatic_enable=false`。
  - `server_opts` にエントリ（空 `{}` でも）がないと `vim.lsp.enable()` されない。`server_opts` をループして `vim.lsp.config()` + `vim.lsp.enable()` し、blink.cmp の capability をマージする。
  - LSP キーは `LspAttach` でバッファローカルに設定: `K` ホバー、`<leader>Ld` 定義、`<leader>Lt` 型定義、`<leader>Lr` 参照、`<leader>Li` 実装、`<leader>Ln` リネーム、`<leader>La` コードアクション、`<leader>Le` 診断 float、`<leader>L]`/`<leader>L[` 次/前の診断。inlay hints 有効、codelens 無効。
  - `format.lua`: `conform.nvim` + `mason-tool-installer.nvim`。`formatters_by_ft`（markdown=prettier, make=mbake, python=black, c=clang-format, rust=rustfmt, bash/zsh/sh=shfmt）。`format_on_save` 有効（`lsp_format="fallback"`, timeout 1000ms）。`exclude_auto_install = { "rustfmt" }`。
  - `highlight.lua`: `nvim-treesitter`（main）のパーサ一覧を `install_parsers` で自動インストール、`own_parsers = { "openscad" }`、`ft_parser_compat`（sh→bash, jsonc→json, typescriptreact→tsx）。`FileType` で `vim.treesitter.start()`、`LspAttach` でセマンティックハイライト無効化。`PackChanged` の update 時に `TSUpdate`。
  - 個別ファイル: `completion.lua`（blink.cmp + LuaSnip + friendly-snippets、キーマップは `preset="none"`）、`rust.lua`（rustaceanvim + nvim-dap/dap-ui + crates.nvim、Cargo.toml 用の `<leader>c*` マップ）、`typescript.lua`（typescript-tools.nvim、ts/tsx を shiftwidth/tabstop=2）、`lsp_signature.lua`（lsp_signature.nvim）。
- プラグイン（`nvim/lua/plugins/`）:
  - `bufctl.lua`: `nvim-bufctl` を `vim.pack.add` し、`require("bufctl").setup({ notifications = false, window = { position = "bottom-left" } })` だけで設定するバッファ管理 UI。
  - `bufferline.lua`: bufferline.nvim（`indicator.style="icon"`, `diagnostics="nvim_lsp"`, NvimTree オフセット）、`BufferLineFill` を `StatusLineNC` にリンク。
  - `filer.lua`: nvim-tree.lua + nvim-web-devicons、image.nvim（backend=kitty, processor=magick_cli, markdown 連携）、mini.files。`<Leader>e` で NvimTreeFocus、`<Leader>E` で mini.files。
  - `dashboard.lua`: dashboard-nvim（header アート、shortcut で `PackUpdate`/Telescope/enew/q、packages 表示）。
  - `colorscheme.lua`: デフォルトは Catppuccin（`transparent_background=true`、`catppuccin-mocha`）で、`assets.palet` の色で String/Number/@property などを上書き。`nightfox`/`vscode` のセットアップ関数も定義されているが呼び出しは catppuccin のみ。`Folded` の背景を `#19345a` に。
  - `git` 系: `gitsigns.lua`（`current_line_blame=true`, `<leader>g]`/`g[`/`gS`/`gR`/`gp`/`gb`/`gw`/`gD`）。
  - `telescope.lua`: telescope.nvim + plenary + telescope-fzf-native、`<leader>ff`/`fg`/`fb`/`fh`/`fd`、ignore に `.git`, `.metadata`, `node_modules`。
  - `toggleterm.lua`: `direction="float"`、`<C-\>` でトグル、float サイズは関数で VimResized に追従、`TermOpen` で `t` モードの `<esc>` マップ。
  - `which_key.lua`、`notify.lua`（nvim-notify を `vim.notify` に設定）、`scrollbar.lua`（nvim-scrollbar + nvim-hlslens）、`marks.lua`、`md_preview.lua`（markview.nvim は `preview.enable=false`、`<leader>mdt` でトグル、peek.nvim はブラウザがある時だけセットアップ）、`mini.lua`（mini.surround）、`ui.lua`（dressing.nvim, clim）、`namu.lua`（`<leader>fs` で Nam symbols）、`translator.lua`（nvim-translator, DeepL の API キーは環境変数 `DEEPL_API_KEY`）、`blackets.lua`（hlchunk.nvim）、`undo.lua`（`nvim.undotree`、`<leader>u`）、`hobby.lua`（nvim-typing, rfc-browser）。
- `nvim/lua/custom/statusline.lua`: `vim.opt.statusline = "%!v:lua.StatusLine()"`。構成は config（`slcolors` → `opts` の2段）→ stat取得（`stat_*` 関数）→ builder（`_create_component_*`）→ dispatcher（`builders` テーブルでデータ駆動、無ければ `_create_component_common`）→ 組立て（`StatusLine`）。セパレータは `_render_sep`。コンポーネント名は `SLComponentName`（mode, macro, buf_nr, buf_mod, fpath, diag, lsp, ts, fmt, ft, ff, enc, pos）。component 追加は `UserSLOpt` と `SLComponentName` に追記し、stat 関数と必要なら builder を追加する。
- カラー・アイコンは `nvim/lua/assets/palet.lua`（fg `#cdd6f4` や blue/orange/green/mono/stat/syntax 等の配列）と `nvim/lua/assets/icons.lua`。
- 外部依存（`README.md`）: Neovim 0.12+, git/curl/wget/unzip, tree-sitter-cli, rust/cargo, npm/Node.js, deno, make + C コンパイラ, Python + pip, imagemagick, JDK, ripgrep/fd。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: 以前の `AGENTS.md` は `PackUpdate` の定義場所を `lua/core/pack.lua`、LSP キーを `g` 接頭辞と書いていたが、現在は `core/commands.lua` に定義があり、LSP キーは `<leader>L` 接頭辞（ホバーのみ `K`）になっている。

> [!NOTE] 経緯: 以前の `AGENTS.md` にあった nvim-bufctl の内部仕様（extmark の優先度、`matchadd` の注意、`winhighlight` と `guicursor` の復元）は外部プラグイン側の実装であり、このリポジトリの設定には含まれない。`nvim/lua/plugins/bufctl.lua` は `vim.pack.add` と `setup` のみの薄い設定になっている。
