#!/usr/bin/env bash
# hyprsunset の色温度を取得/設定するスクリプト
# swaync のカスタムスライダー(cmd_getter/cmd_setter)から呼ばれる
# 使い方: hyprsunset.sh get / hyprsunset.sh set <ケルビン>
set -uo pipefail

# hyprsunset の IPC ソケットのパスを組み立てる
# HYPRLAND_INSTANCE_SIGNATURE がある場合はインスタンス別のディレクトリを使う
SOCKET_PATH="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/hypr"
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    SOCKET_PATH="${SOCKET_PATH}/${HYPRLAND_INSTANCE_SIGNATURE}"
fi
SOCKET_PATH="${SOCKET_PATH}/.hyprsunset.sock"

# 引数の誤りを伝える
usage() {
    echo "使い方: $(basename "$0") {get | set <ケルビン>}" >&2
}

# python3 の Unix ソケットで hyprsunset にコマンドを送る
# 応答を出力し、接続失敗やタイムアウト時は終了コード1で返す
send_ipc() {
    python3 - "$SOCKET_PATH" "$1" <<'PY'
import socket
import sys

sock_path, command = sys.argv[1], sys.argv[2]

try:
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.settimeout(1.0)
        s.connect(sock_path)
        s.sendall(command.encode())
        # 応答が返らない場合もあるため、タイムアウトまで読めた分だけ使う
        chunks = []
        while True:
            try:
                data = s.recv(4096)
            except socket.timeout:
                break
            if not data:
                break
            chunks.append(data)
        sys.stdout.write(b"".join(chunks).decode(errors="ignore").strip())
except OSError:
    # ソケットが無い・接続できない場合は失敗扱い
    sys.exit(1)
PY
}

case "${1:-}" in
get)
    # 現在温度を取得する(接続失敗時はスライダーが最小値に張り付かないよう6500を返す)
    temp="$(send_ipc "temperature")" || temp=""
    if [[ ! "$temp" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        temp="6500"
    fi
    echo "$temp"
    ;;
set)
    if [[ $# -lt 2 || -z "${2:-}" ]]; then
        usage
        exit 2
    fi
    value="$2"
    # 数値以外の引数はエラーにする
    if [[ ! "$value" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        usage
        exit 2
    fi
    # swaync は double で値を渡してくるので四捨五入で整数にしてから送る
    rounded="$(python3 -c 'import sys; print(round(float(sys.argv[1])))' "$value")"
    # 設定変更は応答不要。接続失敗時は静かに終了する
    send_ipc "temperature $rounded" >/dev/null 2>&1 || true
    ;;
*)
    usage
    exit 2
    ;;
esac
