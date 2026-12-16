---
description: 未マージのローカルブランチをマージしてマージ済みブランチを削除する
agent: build
---

以下の手順でローカルブランチを整理して。対象はローカルブランチのみで、リモートブランチは操作しないで。

引数: `$ARGUMENTS`
- `--yes` が含まれていれば確認プロンプトを省略して実行する
- `--yes` 以外の引数があれば base ブランチ名として扱う（未指定なら `main`）

手順:
1. `git status --short --branch` で作業ツリーを確認する。dirty なら中止して状況を報告する。
2. base ブランチを決める。現在ブランチが base でなければ `git switch <base>` で切り替える。
3. `git branch --format='%(refname:short)' --no-merged <base>` で未マージのローカルブランチを列挙する。base と現在ブランチは除外する。
4. 対象ブランチを一覧表示する。`--yes` がなければ `question` ツールでマージ・削除してよいか確認し、拒否されたら中止する。
5. 手順3で列挙した未マージブランチを順に `git merge --no-ff <branch> -m "Merge branch '<branch>'"` でマージする。失敗やコンフリクト時はそこで停止して状態を報告する（reset など破壊的な操作はしない）。
6. `git branch --format='%(refname:short)' --merged <base>` でマージ済みのローカルブランチを列挙し、base と現在ブランチ以外を `git branch -d` で削除する。
7. push はしない。最後にマージ・削除したブランチを報告する。
