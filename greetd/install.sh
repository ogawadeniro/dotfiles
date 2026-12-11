#!/usr/bin/env bash
# greetd + ReGreet を /etc/greetd に配置する
# 使い方: sudo ./greetd/install.sh
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GREETD_DIR="$DOTFILES_DIR/greetd"
TARGET_DIR="/etc/greetd"
STAMP="$(date +%Y%m%d-%H%M%S)"

log() { printf '%s\n' "$*"; }
warn() { printf '警告: %s\n' "$*" >&2; }
die() {
    printf 'エラー: %s\n' "$*" >&2
    exit 1
}

if [ "$(id -u)" -ne 0 ]; then
    die "sudo ./greetd/install.sh で実行してください"
fi

command -v pacman >/dev/null 2>&1 || die "pacman が見つかりません"

# 必要なパッケージ
missing=()
for pkg in greetd-regreet cage; do
    if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
        missing+=("$pkg")
    fi
done
if [ "${#missing[@]}" -gt 0 ]; then
    log "パッケージをインストール: ${missing[*]}"
    pacman -S --needed --noconfirm "${missing[@]}"
fi

# greeterユーザーにGPUアクセス用のグループを付与
if id greeter >/dev/null 2>&1; then
    usermod -aG video,render greeter
else
    warn "greeter ユーザーが見つかりません"
fi

# 既存設定のバックアップ
mkdir -p "$TARGET_DIR"
for name in config.toml regreet.toml regreet.css; do
    if [ -f "$TARGET_DIR/$name" ]; then
        cp -a "$TARGET_DIR/$name" "$TARGET_DIR/$name.bak.$STAMP"
        log "バックアップ: $TARGET_DIR/$name.bak.$STAMP"
    fi
done

# 設定ファイルを配置
install -Dm644 "$GREETD_DIR/config.toml" "$TARGET_DIR/config.toml"
install -Dm644 "$GREETD_DIR/regreet.toml" "$TARGET_DIR/regreet.toml"
install -Dm644 "$GREETD_DIR/regreet.css" "$TARGET_DIR/regreet.css"

# 壁紙をgreeterから読める場所に配置
BG_SRC="$DOTFILES_DIR/hypr/bg_images/ramu_chan.png"
if [ -f "$BG_SRC" ]; then
    install -Dm644 "$BG_SRC" "$TARGET_DIR/background.png"
else
    warn "壁紙が見つかりません: $BG_SRC"
fi

# ユーザーローカルのBizin Gothic NFをシステムフォントにも配置
if [ -n "${SUDO_USER:-}" ]; then
    USER_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
else
    USER_HOME="$HOME"
fi
FONT_SRC="$USER_HOME/.local/share/fonts/ttf/BizinGothicNF_v0.0.4"
FONT_DST="/usr/local/share/fonts/BizinGothicNF"
if [ -d "$FONT_SRC" ]; then
    install -Dm644 "$FONT_SRC/BizinGothicNF-Regular.ttf" "$FONT_DST/BizinGothicNF-Regular.ttf"
    if [ -f "$FONT_SRC/BizinGothicNF-Bold.ttf" ]; then
        install -Dm644 "$FONT_SRC/BizinGothicNF-Bold.ttf" "$FONT_DST/BizinGothicNF-Bold.ttf"
    fi
    fc-cache -f "$FONT_DST" >/dev/null 2>&1 || warn "fc-cache に失敗しました"
else
    warn "Bizin Gothic NF が見つかりません。ReGreetはシステムフォントを使用します"
fi

systemctl enable greetd >/dev/null 2>&1 || warn "greetd のenableに失敗しました"

log ""
log "ReGreetの配置が完了しました"
log "反映するには再起動してください: sudo reboot"
log ""
log "ログイン画面が壊れた場合は Ctrl+Alt+F2 でTTYへ移動し、以下で戻せます:"
log "  sudo cp $TARGET_DIR/config.toml.bak.$STAMP $TARGET_DIR/config.toml"
log "  sudo systemctl restart greetd"
