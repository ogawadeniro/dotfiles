# ブランチ命名・運用規約

## 命名フォーマット

```text
<prefix>/<short-description>
```

- Issue番号がある場合は `<prefix>/<issue-id>-<short-description>`
- 使用文字は小文字英数字とハイフン（`-`）のみ
- アンダースコア・スペース・日本語は使わない
- 全体で40文字以内を目安に短くする

## Prefix 一覧

| prefix | 意味 | 例 |
| --- | --- | --- |
| `feature/` | 新規機能の追加 | `feature/screenshot-quick-capture` |
| `improve/` | 既存機能の改善・拡張、パフォーマンス向上 | `improve/swaync-quick-settings` |
| `fix/` | バグ修正 | `fix/treesitter-ft-compat` |
| `refactor/` | 仕様を変えないコード改善 | `refactor/notify-helper` |
| `test/` | テストに関する変更 | `test/screenshot-dialog` |
| `release/` | リリースに関する変更 | `release/v1.2.0` |
| `docs/` | ドキュメント更新 | `docs/git-workflow-skills` |
| `chore/` | 雑用（ビルド、依存、補助ツール） | `chore/environment-d` |

※ 上記以外の prefix が必要な場合は、理由を説明してから使う（ブランチ作成自体は許可不要）。

## ベースブランチ

- ベースは原則 `main`
- `main` から切る前に、必要なら最新化する（`git pull` は許可を得てから）
- 未マージのブランチの上に別機能を積まない
  - マージ順序が壊れ、revert / cherry-pick が難しくなる
- 並行作業が必要な場合は `git worktree` を使う

## 同一ブランチでよい変更

- 同じ機能の文言・色・余白・サイズなどの調整
- 同じ機能のバグ修正
- 同じ機能に付随するテスト・ドキュメント

## 別ブランチにすべき変更

- 別ファイル群にまたがる独立した改善
- リファクタ、依存更新、全体整形
- 「ついでに」の改善（独立した意図なら分ける）

判断に迷ったら**別ブランチ**を選ぶ。

## 操作時のルール

許可不要・許可制の詳細は `git` スキルの正規リストに従う。

- 作成・切り替えは**許可不要**（dotfilesではライブ設定が変わるため事前に伝える）
- マージ・削除・push / pull・履歴書き換え・stash / worktree は**毎回**許可を得る
- 未コミットの変更がある場合は、コミットする（許可不要）か `git stash`（許可必要）で退避する
- 削除は `git branch -d`（マージ済みのみ）。`-D` は明示的な許可がある場合のみ
- `main` / `master` / `develop` / `dev` / `release/*` の削除・履歴書き換えは禁止
