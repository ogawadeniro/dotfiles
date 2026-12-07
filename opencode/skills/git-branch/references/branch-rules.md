# ブランチ命名・運用規約

## 命名フォーマット

`<prefix>/<issue-id>-<short-description>`（Issue番号がない場合は `<prefix>/<short-description>`）

* **使用文字**: 小文字英数字とハイフン（`-`）のみ使用（アンダースコアやスペースは使わない）
* **長さ**: 全体で40文字以内を目安に簡潔にする

## Prefix 一覧

* `feat/`: 新機能の追加（例: `feat/123-add-login-api`）
* `fix/`: バグ修正（例: `fix/456-null-pointer-error`）
* `hotfix/`: 本番環境の緊急バグ修正（例: `hotfix/payment-timeout`）
* `refactor/`: 機能変更を伴わないリファクタリング
* `docs/`: ドキュメントのみの更新
* `chore/`: ビルド設定、依存関係、CI/CD の更新
