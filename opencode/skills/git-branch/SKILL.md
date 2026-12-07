---
name: git-branch
description: ブランチの作成・切り替え・命名・マージ・削除・整理を依頼されたとき、またはwork-intakeの判定で新しいブランチが必要になったときに使用する。ベースブランチ・未マージ状態・作業ツリーを確認し、毎回許可を得て操作する。
metadata:
  opencode/autoinvoke: true
---

# Git ブランチ操作・管理ワークフロー

## 前提（AGENTS.md との関係）

- `git add` / `git commit` は**毎回許可**が必要。
- ブランチ作成・切り替え・マージ・push / pull・ブランチ削除も**毎回許可**が必要。
- 一度許可された操作でも、次の操作では再度確認する。

## 実行フロー

### 1. work-intake の判定を確認する

先に `work-intake` を実施し、以下を決めておく。

- 現在のブランチとその目的
- 今回の依頼のスコープ
- 同一ブランチでよいか、別ブランチが必要か

未実施の場合は、先にスコープ判定を行う。

### 2. 現状把握

```sh
git status --short --branch
git branch -vv
git log --oneline -5
git branch --no-merged main
```

確認すること:
- 現在のブランチ
- 未コミットの変更
- main に未マージのブランチ
- 直近コミットの意図

### 3. ブランチ計画を立てる

- ベースは原則 `main`
- ブランチ名は `references/branch-rules.md` と AGENTS.md の prefix に従う
- **未マージのブランチの上に別機能を積まない**
- 現在ブランチが未マージで、新しい依頼が別物なら:
  1. 先に現在ブランチを main へマージする（許可を得る）
  2. または `git worktree` で並行作業する
  3. どうしても積む場合は、理由とリスクを宣言して許可を得る

計画として提示する内容:

```text
【ブランチ計画】
現在: <branch>（目的: <...> / mainへ未マージ: yes/no）
新規: <prefix/name>
ベース: main
理由: <scopeが別 / 現在ブランチを汚さない など>
作業ツリー: clean / 未コミットあり（扱い: commit / stash / 持ち越し）
```

### 4. 許可を得る

実行するコマンドと影響範囲を提示し、**毎回**許可を得る。
許可は `question` ツールの**選択肢型プロンプト**（複数選択・単一選択のどちらでも可）で行い、
作成・切替・マージ・削除・push などを選択肢として提示する。

対象:
- `git switch -c`（作成）
- `git switch`（切り替え）
- `git merge` / `git rebase`
- `git branch -d` / `-D`
- `git push` / `git pull`
- `git stash`（未コミット変更の退避）

### 5. 実行

未コミットの変更がある場合:

- コミットできる変更は先にコミットする（add/commitも許可を得てから）
- 退避が必要な場合は `git stash` の許可を得る
- 作業ツリーを汚したまま切り替えない

作成:

```sh
git switch main
git switch -c <prefix/name>
```

※ `git pull` が必要な場合は別途許可を得る。

### 6. このリポジトリ特有の注意（dotfiles）

`~/.config/*` の多くは `~/.dotfiles/*` への symlink。
ブランチを切り替えると**ライブの設定ファイルも切り替わる**。

- 切り替え前に「ライブ設定が変わる」ことを伝える
- 並行作業や未マージ機能を残したい場合は `git worktree` を使う
- 作業後は元のブランチに戻す（これも許可を得る）

### 7. マージ・削除

マージ前:
- マージ元/先のブランチ名
- fast-forward 可能か
- コンフリクトの可能性

削除前:
- `git branch --merged main` でマージ済みか確認
- `-d`（安全な削除）を使う。`-D` は明示的な許可がある場合のみ

push は**絶対に**許可を得てから。過去の許可を流用しない。

## ガードレール

- `git branch -D`、`git reset --hard`、`git push --force` / `--force-with-lease` は明示的な許可なしに禁止
- push 済み・共有ブランチの rebase は行わない（マージを優先）
- `main` / `master` / `develop` / `release/*` の削除・履歴書き換えは禁止
- 未コミットの変更を抱えたまま切り替えない
- 未マージブランチの上に別機能を積まない
- コンフリクトは自動解決で押し切らず、選択肢を提示する

## 掃除

- マージ済みブランチを `git branch --merged main` で確認
- 削除対象を一覧提示して許可を得る
- リモート追跡の整理は `git fetch --prune`（許可を得る）

## 参照

- `references/branch-rules.md` — 命名・ベース・運用規約
- `work-intake` スキル — スコープ判定とブランチ選択
