---
topic: overview
kind: spec
updated: 2026-12-25
commit: d6373ed
---

# git

## 現在の仕様

- `git/.gitconfig` は `install.sh` の `install_common` で `~/.gitconfig` に symlink される。`git/.git_commit_template` も同様に `~/.git_commit_template` に symlink される。
- `git/.gitconfig` の内容:
  - `[user]` に `name` と `email` を設定する。
  - `[commit] template = ~/.git_commit_template` — コミットテンプレートを参照する。
  - `[init] defaultBranch = main`。
- `git/.git_commit_template` は `<Tag>: <Subject>` 形式を定義し、本文はコメントとしてタグ一覧を書く。タグは `feat`（新機能）, `fix`（バグ修正）, `improve`（既存機能の向上）, `remove`（削除）, `docs`（ドキュメントのみ）, `style`（動作に影響しない整形）, `refactor`（改善）, `perf`（パフォーマンス）, `test`（テスト）, `chore`（ビルド・依存・補助ツール）。
- `git` ディレクトリは `install.sh` で symlink が作成される（以前は手動だったが現在は `install_common` に対応済み）。
- git 操作のルール（許可不要・許可制の区分）は `opencode/skills/git/SKILL.md` に定義する。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: 以前の `AGENTS.md` は「`git/` は `~/` 直下に symlink（install 未対応、手動）」と書いていたが、現在は `install.sh` の `install_common` が `create_link` で対応している。
