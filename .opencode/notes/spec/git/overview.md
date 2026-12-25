---
topic: overview
kind: spec
updated: 2026-12-25
commit: 6959dd4
---

# git

## 現在の仕様

- `install.sh` の `install_common` が、`git/.gitconfig` を `~/.gitconfig`、`git/.git_commit_template` を `~/.git_commit_template` へ個別に `create_link` で symlink する（`install.sh` 44〜45行目）。`git/` ディレクトリ自体は symlink しない。
- `git/.gitconfig` の内容:
  - `[user]` に `name` と `email` を設定する。
  - `[commit] template = ~/.git_commit_template` — コミットテンプレートを参照する。
  - `[init] defaultBranch = main`。
- `git/.git_commit_template` は `<Tag>: <Subject>` 形式を定義し、本文はコメントとしてタグ一覧を書く。タグは `feat`（新機能）, `fix`（バグ修正）, `improve`（既存機能の向上）, `remove`（削除）, `docs`（ドキュメントのみ）, `style`（動作に影響しない整形）, `refactor`（改善）, `perf`（パフォーマンス）, `test`（テスト）, `chore`（ビルド・依存・補助ツール）。
- git 操作のルール（許可不要・許可制の区分）は `opencode/skills/git/SKILL.md` に定義する。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: 以前の `AGENTS.md` は「`git/` は `~/` 直下に symlink（install 未対応、手動）」と書いていたが、現在は `install.sh` の `install_common` が `create_link` で個別ファイルを symlink する。
