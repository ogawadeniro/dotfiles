---
name: git
description: git操作（add/commit/branch/merge/push/pull/fetch/stash/worktree など）の許可・禁止ルールを確認するときに使用する。許可不要の操作と、questionツールで毎回許可を得る操作の正規リスト、push・履歴書き換えの禁止事項、コミット後の報告義務を定める。
metadata:
  opencode/autoinvoke: true
---

# Git 共通ルール（許可・禁止）

git操作の前に確認する、許可不要・許可制の正規リスト。work-intake / git-branch / git-commit からはこのスキルを参照する。

## 許可不要で実行してOK

スコープと品質を確認したうえで、許可を取らずに実行してよい。

- `git add` / `git commit`（通常のコミット）
- ブランチの作成・切り替え（`git switch -c`、`git switch`、`git branch <name>`、`git checkout -b` / `git checkout <branch>`）。切ったブランチは事後報告すること。

ただし、コミット前に**スコープ・機密情報・粒度**を確認し、問題があれば止めること。コミット後はブランチ名・コミットハッシュ・対象ファイルを報告すること。

## 許可制（毎回 `question` で確認）

以下は危険なので、**毎回必ず**りょうまの許可を得てから実行する。一度許可された操作でも、次の操作では再度確認する。

- マージ、rebase、cherry-pick、reset --hard、amend など履歴を書き換える操作
- push / force push / push --force-with-lease
- pull / fetch などリモートと通信する操作
- ブランチ削除（`git branch -d` / `-D`）やブランチ名変更
- `git stash`、`git worktree add/remove` など作業ツリーを動かす操作
- `git checkout -- <path>` / `git restore` など、作業ツリーを破棄する操作
- tag / remote の変更など、上記以外の共有状態や履歴に影響するgit操作

確認の仕方:

- `question` ツールの**選択肢型プロンプト**（複数選択・単一選択のどちらでも可）を使い、実行する操作を選択肢として提示する。単一操作でも選択肢形式にする。
- 実行するコマンドと影響範囲を添える。

## 禁止・注意事項

- **特に push は絶対に勝手にやらない。** 最も危険な操作。
- `git branch -D`、`git reset --hard`、`git push --force` / `--force-with-lease` は明示的な許可なしに禁止。
- `--no-verify` はユーザーの明示的な指示がない限り禁止。
- `main` / `master` / `develop` / `release/*` の削除・履歴書き換えは禁止。
- push 済み・共有ブランチの rebase は行わない（マージを優先）。
- 誤って許可制の操作をしたら、必要なら操作を取り消す。

## 参照

- `work-intake` — 編集前のスコープ判定とブランチ選択
- `git-branch` — ブランチ操作と命名
- `git-commit` — コミットの作成と整理
