#!/usr/bin/env bash
# herdr/plugins.list に書かれたHerdrプラグインと、エージェント統合をインストール/更新する
set -euo pipefail

if ! command -v herdr >/dev/null 2>&1; then
    echo "herdr が見つからないため、プラグインのインストールをスキップします" >&2
    exit 0
fi

list="$(dirname "$0")/plugins.list"
while IFS='|' read -r src ref; do
    # 空行とコメント行をスキップ
    [[ -z "${src// /}" || "$src" == \#* ]] && continue
    args=(plugin install --yes)
    if [[ -n "${ref// /}" ]]; then
        args+=(--ref "$ref")
    fi
    herdr "${args[@]}" "$src"
done < "$list"

# 既存のGitHub管理プラグインを更新
herdr plugin update --yes

# opencode 連携（エージェント状態報告 + TUI セッション報告）をインストール/更新
# 冪等なので、既に current なら何も変更しない
herdr integration install opencode
