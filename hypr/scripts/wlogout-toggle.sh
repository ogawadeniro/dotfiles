#!/usr/bin/env bash
# Super+X で wlogout を開閉する
set -euo pipefail

if pgrep -x wlogout >/dev/null 2>&1; then
    # すでに開いている場合は閉じる
    pkill -x wlogout || true
else
    # 閉じている場合は起動する
    exec wlogout
fi
