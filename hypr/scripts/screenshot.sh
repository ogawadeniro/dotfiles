#!/usr/bin/env bash
# Printキーから呼ばれるスクリーンショットスクリプト
# 通常: モード選択 → 撮影 → 保存先選択 → クリップボードコピー & 通知
# quick: 全画面を撮影 → デフォルトの保存先へ保存
set -euo pipefail

save_dir="$HOME/ScreenShots"
mkdir -p "$save_dir"

# 引数が quick なら全画面を即保存(モード選択・保存ダイアログなし)
quick=0
if [[ "${1:-}" == "quick" ]]; then
    quick=1
fi

# ------------------------------------------------------------------
# 1. 撮影モードを選択(quickは全画面固定)
# ------------------------------------------------------------------
if [[ $quick -eq 1 ]]; then
    mode="画面"
else
    mode="$(printf 'ウィンドウ\n画面\n範囲選択\n' | vicinae dmenu \
        -n 'スクリーンショット' -p '撮影モードを選択' \
        --no-footer --no-quick-look)" || exit 0
    [[ -n "${mode:-}" ]] || exit 0 # Escでキャンセル
    # モード選択ダイアログの閉じアニメーションが撮影に映らないよう待つ
    sleep 0.25
fi

# ------------------------------------------------------------------
# 2. 一時ファイルに撮影
# ------------------------------------------------------------------
tmp="$(mktemp --suffix=.png)"
trap 'rm -f "$tmp"' EXIT

case "$mode" in
ウィンドウ)
    # 表示中ウィンドウの矩形をslurpに渡してクリック選択(hyprshotのwindowモード相当)
    boxes="$(python3 -c '
import json, subprocess

monitors = json.loads(subprocess.check_output(["hyprctl", "monitors", "-j"]))
clients = json.loads(subprocess.check_output(["hyprctl", "clients", "-j"]))

# 各モニタで表示中のワークスペースID
active = {m["activeWorkspace"]["id"] for m in monitors}

# 画面全体の論理座標範囲(画面外にはみ出すウィンドウのクリップ用)
def logical_size(m):
    if m.get("transform", 0) % 2 == 0:
        return round(m["width"] / m["scale"]), round(m["height"] / m["scale"])
    return round(m["height"] / m["scale"]), round(m["width"] / m["scale"])

min_x = min(m["x"] for m in monitors)
min_y = min(m["y"] for m in monitors)
max_x = max(m["x"] + logical_size(m)[0] for m in monitors)
max_y = max(m["y"] + logical_size(m)[1] for m in monitors)

for c in clients:
    if not c.get("mapped") or c.get("hidden"):
        continue
    if c.get("workspace", {}).get("id") not in active:
        continue
    x, y = c["at"]
    w, h = c["size"]
    x2 = min(x + w, max_x)
    y2 = min(y + h, max_y)
    x = max(x, min_x)
    y = max(y, min_y)
    if x2 > x and y2 > y:
        print(f"{x},{y} {x2 - x}x{y2 - y}")
')"
    [[ -n "${boxes:-}" ]] || {
        notify-send "スクリーンショット" "撮影できるウィンドウがありません"
        exit 1
    }
    # slurp -r: 用意した矩形の中からクリックで1つ選ぶ
    geometry="$(slurp -r <<<"$boxes")" || exit 0
    [[ -n "${geometry:-}" ]] || exit 0
    sleep 0.1 # 選択オーバーレイの閉じアニメーション対策
    grim -g "$geometry" "$tmp"
    ;;
画面)
    # 全出力をまとめて撮影
    grim "$tmp"
    ;;
範囲選択)
    # slurpで範囲選択(-dで寸法表示)
    region="$(slurp -d)" || exit 0
    sleep 0.1 # 選択オーバーレイの閉じアニメーション対策
    grim -g "$region" "$tmp"
    ;;
esac

# 撮影に失敗していたら保存ダイアログを出さない
[[ -s "$tmp" ]] || {
    notify-send "スクリーンショット" "撮影に失敗しました"
    exit 1
}

# ------------------------------------------------------------------
# 3. 保存先・ファイル名を選択(デフォルトはタイムスタンプ)
# ------------------------------------------------------------------
default_name="$(date +%Y%m%d_%H%M%S).png"
if [[ $quick -eq 1 ]]; then
    # quickはデフォルトの保存先にそのまま保存
    dest="$save_dir/$default_name"
else
    dialog="$HOME/.config/hypr/scripts/screenshot-save-dialog.py"
    if python3 -c 'import gi; gi.require_version("Gtk", "4.0")' >/dev/null 2>&1 && [[ -f "$dialog" ]]; then
        # プレビュー付きGTK4ダイアログ
        dest="$(python3 "$dialog" "$tmp" "$save_dir" "$default_name")" || exit 0
    else
        # python-gobjectが無い場合はzenityにフォールバック
        dest="$(GDK_DEBUG=no-portals zenity --file-selection --save \
            --title='スクリーンショットを保存' \
            --filename="$save_dir/$default_name" \
            --file-filter='PNG 画像 | *.png')" || exit 0
    fi
fi

[[ -n "${dest:-}" ]] || exit 0             # 空出力はキャンセル扱い
[[ "$dest" = /* ]] || dest="$HOME/$dest"   # 念のため絶対パスにそろえる

# 拡張子がなければ.pngを補う(大文字小文字は無視)
shopt -s nocasematch
[[ "$dest" == *.png ]] || dest="${dest}.png"
shopt -u nocasematch

if ! mv -- "$tmp" "$dest"; then
    trap - EXIT # 保存に失敗した時は一時ファイルを残す
    notify-send -a "Screenshot" "スクリーンショット" "保存に失敗しました(一時ファイル: $tmp)"
    exit 1
fi
trap - EXIT

[[ -s "$dest" ]] || {
    notify-send -a "Screenshot" "スクリーンショット" "保存したファイルが空です: $dest"
    exit 1
}

# ------------------------------------------------------------------
# 4. クリップボードへコピー & 通知(サムネイル付き)
# ------------------------------------------------------------------
wl-copy --type image/png <"$dest" || true     # コピー失敗しても保存自体は成功扱い
notify-send -a "Screenshot" -i "$dest" "スクリーンショット" "保存しました: $dest" || true
