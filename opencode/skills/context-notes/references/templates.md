# context-notes テンプレート

## INDEX

保存先: `.opencode/notes/INDEX.md`

「パス」列は `.opencode/notes/` からの相対パスで書く。

```markdown
# context-notes INDEX

## 進行中の作業（handoff）

| 機能 | トピック | パス | 一言 |
|---|---|---|---|
| <feature> | <topic> | `handoff/<feature>/<topic>.md` | 現在の作業状態の要約 |

## 仕様（spec）

| 機能 | トピック | パス | 一言 |
|---|---|---|---|
| <feature> | <topic> | `spec/<feature>/<topic>.md` | 現在の仕様の要約 |
```

項目がないセクションは見出しを残して「なし」と書く。

## spec

保存先: `.opencode/notes/spec/<feature>/<topic>.md`

```markdown
---
topic: <topic>
kind: spec
updated: YYYY-MM-DD
commit: <HEAD short SHA（コードを確認した時点。ノートのコミット前でよい）>
---

# <topic>

## 現在の仕様

- 現在形・断定で書く。ファイルパスやシンボルを添えてコードと紐付ける。

## 注釈（現在の仕様ではない情報）

> [!NOTE] 経緯: なぜこうなっているか。

> [!TODO] 今後: 予定している変更。
```

## handoff

保存先: `.opencode/notes/handoff/<feature>/<topic>.md`

```markdown
---
topic: <topic>
kind: handoff
date: YYYY-MM-DD
branch: <branch>
status: active
---

# <topic>

## 目的

## 現状

## 次の一手

## 参照
```
