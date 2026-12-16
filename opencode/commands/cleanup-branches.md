---
description: 未マージのローカルブランチをマージしてマージ済みブランチを削除する
agent: build
---

以下の手順でローカルブランチを整理して。対象はローカルブランチのみで、リモートブランチは操作しないで。

引数解析: `$ARGUMENTS`
- `$ARGUMENTS` をトークン分割し、`--yes` を取り除く。
- 残りが0個なら base は `main`、1個ならそれを base とする。
- 2個以上残った場合や、`--yes` 以外の `-` で始まるトークンがある場合は、何も変更せず中止して報告する。
- `--yes` は確認を省略するだけで、対象ブランチの一覧表示は常に行う。

手順:
1. `git status --short --branch` で作業ツリーを確認し、dirty なら中止して報告する。あわせて `git rev-parse --git-path <name>` で取得した `MERGE_HEAD` / `REBASE_HEAD` / `CHERRY_PICK_HEAD` / `REVERT_HEAD` / `rebase-merge` / `rebase-apply` 等のパスが存在しないことも確認し、merge/rebase/cherry-pick 等が進行中なら中止する。
2. base ブランチを決める。base ブランチが他の worktree でチェックアウト中なら `git switch <base>` せず中止して報告する。現在ブランチが base でなければ `git switch <base>` で切り替える。
3. `git branch --format='%(refname:short)' --no-merged <base>` で未マージのローカルブランチを、`git branch --format='%(refname:short)' --merged <base>` でマージ済みのローカルブランチを列挙する（base と現在ブランチは除外）。`git worktree list --porcelain` の `branch refs/heads/<name>` を確認し、他の worktree でチェックアウト中のブランチは削除対象から除外し、一覧でスキップする旨を表示する。
4. 「マージ対象」（未マージ）と「削除対象」（既存のマージ済み + マージ対象のうちマージ成功後に削除するもの、worktree 使用中を除く）を分けて一覧表示し、最終的に削除されるブランチを確認できるようにする。`--yes` がなければ `question` ツールで承認を求め、拒否されたら中止する（`--yes` でも一覧表示は省略しない）。
5. 未マージブランチは列挙された順にそのまま `git merge --no-ff <branch> -m "Merge branch '<branch>'"` でマージする。失敗やコンフリクト時はそこで停止して状態を報告する（reset など破壊的な操作はしない）。
6. 手順5の後に `git branch --format='%(refname:short)' --merged <base>` を再取得して削除対象を確定し、base と現在ブランチと worktree 使用中のブランチ以外を `git branch -d` で削除する。`git branch -d` が失敗した場合はそこで停止して状態を報告する。
7. push はしない。最後にマージ・削除したブランチとスキップしたブランチを報告する。
