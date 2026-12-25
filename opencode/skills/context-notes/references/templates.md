# context-notes テンプレート

## spec

保存先: `.opencode/notes/spec/<topic>.md`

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

保存先: `.opencode/notes/handoff/<topic>.md`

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
