---
topic: overview
kind: spec
updated: 2026-12-25
commit: abb179b
---

# opencode

## 現在の仕様

- `opencode/` が `install.sh` で `~/.config/opencode` に symlink される。設定ファイル構成:
  - `opencode/opencode.jsonc` — メイン設定
  - `opencode/cli.json` — TUI 設定
  - `opencode/AGENTS.md` — グローバルエージェントルール
  - `opencode/agents/` — `implementer.md`, `note-writer.md`, `reviewer.md`
  - `opencode/skills/` — `context-notes`, `delegate-implementation`, `git`, `git-branch`, `git-commit`, `work-intake`
  - `opencode/commands/cleanup-branches.md` — 未マージのローカルブランチをマージしてマージ済みを削除するコマンド
  - `opencode/plugins/herdr-agent-state.js`（herdr 生成、`.gitignore` 対象）、`opencode/plugins/herdr-subagent-progress/server.js`
  - `opencode/herdr-tui-session.js`, `opencode/herdr-opencode/`, `opencode/tui.jsonc`（herdr 生成、`.gitignore` 対象）
- `opencode.jsonc`: `default_agent = "plan"`。`agents` で `build`/`plan`/`general`/`compaction` は `opencode-go/deepseek-v4.1-flash#high`、`explore`/`title`/`summary` は `#low`。`permissions` で `shell` の `rm -rf *` と `sudo *` を deny。`formatter: true`, `lsp: true`。`compaction` は `auto: true`, `background: true`, `keep.tokens: 8000`, `buffer: "85%"`。`tool_output` は `max_lines: 500`, `max_bytes: 20000`。`experimental` に `todo: true`, `subagent_depth: 2`。`watcher.ignore` に node_modules/.git/plugins/herdr のランタイム類を指定。
- `cli.json`: テーマ `catppuccin-macchiato`、leader `ctrl+x`、`prompt.editor` は `<leader>e`、attention notifications 有効、diffs wrap "word"、session は sidebar auto / scrollbar false / thinking hide、animations true、`plugins: ["./herdr-opencode"]`。
- `tui.jsonc` は herdr が生成する（編集しない）。中身は `plugin: ["./herdr-tui-session.js"]`。`opencode/.gitignore` は `node_modules`, `package.json`, `package-lock.json`, `bun.lock`, `.gitignore` を除外する。
- herdr 連携: `herdr/install-plugins.sh` が `herdr/plugins.list` のプラグインを `herdr plugin install --yes` し、`herdr plugin update --yes`、最後に `herdr integration install opencode` を実行する。`herdr integration install opencode` が `opencode/plugins/herdr-agent-state.js`・`opencode/herdr-tui-session.js`・`opencode/herdr-opencode/`・`opencode/tui.jsonc` を生成する。`herdr-agent-state.js` は herdr 管理ファイルで、直接編集しない。
- `herdr/plugins.list` には `ogawadeniro/agent-discord-notify|main` がある。Discord Webhook URL は秘密情報で、`herdr plugin config-dir dotfiles.agent-discord-notify` 配下の `.env` に手動設定する（`.gitignore` 対象）。
- `opencode/plugins/herdr-subagent-progress/server.js` は herdr の Agent サイドバーへサブエージェント状態を metadata トークン `subagents` として報告するプラグイン。子セッションの状態イベントを親（root）単位に集計する。
- npm 依存は `@opencode-ai/plugin`（`opencode/package.json` は `.gitignore` 対象）。`package.json` の指定バージョンは `1.17.7`。
- `opencode/skills/` の各スキルは frontmatter の `name`/`description` で定義される。`opencode/agents/` は `mode: subagent` で、モデルは `implementer`/`note-writer` が `opencode-go/deepseek-v4.1-flash#high`、`reviewer` が `#low`。`implementer` は git の `status`/`diff`/`log`/`show`/`add`/`commit`/`branch --show-current` のみ許可（`commit --amend` は deny、question/subagent も deny）。`reviewer` は edit と shell を全面 deny し、git の読み取り4種のみ許可。
- `opencode/agents/note-writer.md`: edit は `.opencode/notes/**` に加え、重複整理用に `AGENTS.md` と `opencode/AGENTS.md` も許可。git は `status`/`diff`/`log`/`show`、`add` は `.opencode/notes/INDEX.md*` / `.opencode/notes/spec*` / `AGENTS.md*` / `opencode/AGENTS.md*` のみ、`commit -m` / `rev-parse` / `branch --show-current` が許可（`commit --amend` / `--no-verify` / `-a` は deny、question/subagent も deny）。`handoff` は gitignore 対象なので `git add` の許可対象に含めない。`AGENTS.md` の変更はノートと同じ仕様・詳細の重複整理のみに限定し、エージェント運用ルールは変更しない。
- `opencode/skills/context-notes/SKILL.md` の「AGENTS.md との棲み分け」: プロジェクトの仕様・詳細はコンテキストノートに書き、`AGENTS.md` には詳細を書かずコンテキストノートの参照だけを書く（同じ内容を重複させない）。ノートに `AGENTS.md` のエージェント運用ルール（言語・開発方針など）を書かない（逆方向の重複も禁止）。ノートの作成・更新時に `AGENTS.md`（リポジトリ直下と `opencode/AGENTS.md` などの関連ファイル）を確認し、ノートと同じ仕様・詳細が書かれていたら `AGENTS.md` 側を参照だけに置き換える。この整理も `note-writer` が行う（対象は `.opencode/notes/` と `AGENTS.md` 系ファイルのみ）。
- herdr 本体の設定は `herdr/config.toml`（`herdr/` は `~/.config/herdr` に symlink）。prefix `ctrl+j`、lazygit バインド、サイドバーのサブエージェント表示、テーマ `catppuccin`。
