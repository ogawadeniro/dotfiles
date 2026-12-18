#!/usr/bin/env bash
# .dotfiles が依存する外部ツールをまとめてインストールする
# Arch Linux は pacman + AUR、Ubuntu/Debian は apt + 公式インストーラを使う
set -uo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 公式インストーラが入れるユーザーローカルのbinを先に参照する
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$HOME/.deno/bin:$PATH"

MIN_NVIM_VERSION="0.12.0" # README の「Neovim 0.12+」と揃える
MIN_NODE_MAJOR=18         # notify.mjs の fetch / AbortSignal.timeout に必要

CHECK_ONLY=0
DRY_RUN=0
INSTALL_DESKTOP=1
INSTALL_OPTIONAL=1
ASSUME_YES=0
APT_UPDATED=0
MISSING=0

# ------------------------------------------------------------------------------
# ログ出力
# ------------------------------------------------------------------------------
# 端末以外や NO_COLOR 指定時は色を付けない
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    C_RESET=$'\033[0m'
    C_CYAN=$'\033[36m'
    C_YELLOW=$'\033[33m'
    C_RED=$'\033[31m'
    C_BOLD_GREEN=$'\033[1;32m'
    C_BOLD_RED=$'\033[1;31m'
else
    C_RESET=""
    C_CYAN=""
    C_YELLOW=""
    C_RED=""
    C_BOLD_GREEN=""
    C_BOLD_RED=""
fi

info() { printf '%s==> %s%s\n' "$C_CYAN" "$*" "$C_RESET"; }
log() { printf '%s\n' "$*"; }
warn() { printf '%s警告: %s%s\n' "$C_YELLOW" "$*" "$C_RESET" >&2; }
die() {
    printf '%sエラー: %s%s\n' "$C_RED" "$*" "$C_RESET" >&2
    exit 1
}

usage() {
    cat <<'EOF'
使い方: ./install_dependencies.sh [オプション]

.dotfiles の各設定が依存する外部ツールを一括でインストールするよ。

オプション:
  --check         インストールせず、依存が揃っているか確認だけする
  --dry-run       実行するコマンドを表示するだけで、実際には変更しない
  --no-desktop    Hyprland / waybar などのデスクトップ環境ツールを除外する
  --no-optional   tldr / rbenv などの任意ツールを除外する
  -y, --yes       確認プロンプトを出さずに実行する
  -h, --help      このヘルプを表示する

対応ディストリビューション:
  - Arch Linux (pacman + yay/paru。無ければ yay-bin をビルド)
  - Ubuntu / Debian (apt + 公式インストーラ)

手動で必要なもの:
  - Discord の Webhook URL（秘密情報なのでスクリプトでは設定しない）
  - Bizin Gothic NF（任意。~/.local/share/fonts に手動配置）
EOF
}

# ------------------------------------------------------------------------------
# 引数
# ------------------------------------------------------------------------------
while [ "$#" -gt 0 ]; do
    case "$1" in
    --check) CHECK_ONLY=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --no-desktop) INSTALL_DESKTOP=0 ;;
    --no-optional) INSTALL_OPTIONAL=0 ;;
    -y | --yes) ASSUME_YES=1 ;;
    -h | --help)
        usage
        exit 0
        ;;
    *)
        warn "不明なオプション: $1"
        usage
        exit 2
        ;;
    esac
    shift
done

# ------------------------------------------------------------------------------
# OS・ディストリビューション判定
# ------------------------------------------------------------------------------
[ -r /etc/os-release ] || die "/etc/os-release が読めません"
# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-} ${ID_LIKE:-}" in
*arch*) DISTRO="arch" ;;
*ubuntu* | *debian*) DISTRO="debian" ;;
*) die "未対応のディストリビューションです: ${PRETTY_NAME:-unknown}" ;;
esac

# ------------------------------------------------------------------------------
# 共通ヘルパー
# ------------------------------------------------------------------------------
run_sudo() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        die "sudo が見つかりません。rootで実行するか sudo を入れてください"
    fi
}

# $1 >= $2 なら成功
version_ge() {
    [ -n "${1:-}" ] && [ -n "${2:-}" ] || return 1
    [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | sed -n '1p')" = "$2" ]
}

aur_helper() {
    if command -v yay >/dev/null 2>&1; then
        command -v yay
    elif command -v paru >/dev/null 2>&1; then
        command -v paru
    fi
}

apt_update_once() {
    [ "$APT_UPDATED" -eq 1 ] && return 0
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) apt-get update"
    else
        run_sudo apt-get update
    fi
    APT_UPDATED=1
}

# パッケージリポジトリに存在するか
has_pkg() {
    if [ "$DISTRO" = "arch" ]; then
        # -q を付けないのは、SIGPIPE で pacman 側が失敗扱いになるのを避けるため
        LC_ALL=C pacman -Ssq "^$1$" 2>/dev/null | grep -Fx "$1" >/dev/null
    else
        apt-cache show "$1" >/dev/null 2>&1
    fi
}

# 存在するパッケージだけをインストールする
pkg_install() {
    [ "$#" -eq 0 ] && return 0

    local p
    local -a avail=()
    local -a missing=()

    for p in "$@"; do
        if has_pkg "$p"; then
            avail+=("$p")
        else
            missing+=("$p")
        fi
    done

    if [ "${#missing[@]}" -gt 0 ]; then
        for p in "${missing[@]}"; do
            warn "この環境のリポジトリに無いためスキップ: $p"
        done
    fi

    [ "${#avail[@]}" -eq 0 ] && return 0

    info "パッケージをインストール: ${avail[*]}"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) ${avail[*]}"
        return 0
    fi

    if [ "$DISTRO" = "arch" ]; then
        run_sudo pacman -S --needed --noconfirm "${avail[@]}"
    else
        apt_update_once
        run_sudo apt-get install -y "${avail[@]}"
    fi
}

# AURパッケージをインストールする
aur_install() {
    [ "$#" -eq 0 ] && return 0

    if [ "$DISTRO" != "arch" ]; then
        return 0
    fi

    local helper
    helper="$(aur_helper)"
    if [ -z "$helper" ]; then
        warn "AURヘルパー(yay/paru)が無いためスキップ: $*"
        return 0
    fi

    local p
    local -a avail=()
    local -a missing=()

    for p in "$@"; do
        if "$helper" -Si "$p" >/dev/null 2>&1; then
            avail+=("$p")
        else
            missing+=("$p")
        fi
    done

    if [ "${#missing[@]}" -gt 0 ]; then
        for p in "${missing[@]}"; do
            warn "AURに見つからないためスキップ: $p"
        done
    fi

    [ "${#avail[@]}" -eq 0 ] && return 0

    info "AURパッケージをインストール: ${avail[*]}"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) $helper -S --needed --noconfirm ${avail[*]}"
        return 0
    fi

    "$helper" -S --needed --noconfirm "${avail[@]}"
}

# AURヘルパーが無ければ yay-bin をビルドする
ensure_aur_helper() {
    [ "$DISTRO" = "arch" ] || return 0
    [ -n "$(aur_helper)" ] && return 0

    warn "AURヘルパー(yay/paru)が見つかりません"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) base-devel と yay-bin を導入"
        return 0
    fi

    if [ "$(id -u)" -eq 0 ]; then
        warn "rootではmakepkgを実行できないため、AURパッケージはスキップします"
        return 0
    fi

    run_sudo pacman -S --needed --noconfirm base-devel git

    local tmp
    tmp="$(mktemp -d)"
    if git clone --depth=1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"; then
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm) ||
            warn "yay-bin のビルドに失敗しました"
    else
        warn "yay-bin の取得に失敗しました"
    fi
    rm -rf "$tmp"
    hash -r
}

# URLのインストーラを実行する
install_from_url() {
    local url="$1"
    local interpreter="$2"
    shift 2

    info "公式インストーラを実行: $url"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) curl -fsSL $url | $interpreter $*"
        return 0
    fi

    curl -fsSL "$url" | "$interpreter" "$@"
}

# ------------------------------------------------------------------------------
# 各ツールのインストール
# ------------------------------------------------------------------------------
nvim_version() {
    nvim --version 2>/dev/null | head -n 1 | awk '{print $2}' | sed 's/^v//'
}

ensure_neovim() {
    if command -v nvim >/dev/null 2>&1 &&
        version_ge "$(nvim_version)" "$MIN_NVIM_VERSION"; then
        log "OK   neovim: $(nvim_version)"
        return 0
    fi

    pkg_install neovim
    hash -r

    if command -v nvim >/dev/null 2>&1 &&
        version_ge "$(nvim_version)" "$MIN_NVIM_VERSION"; then
        log "OK   neovim: $(nvim_version)"
        return 0
    fi

    warn "Neovim ${MIN_NVIM_VERSION}+ が無いため公式tarballを導入します"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) Neovim公式tarballを ~/.local/opt に展開"
        return 0
    fi

    install_neovim_tarball
}

install_neovim_tarball() {
    local arch name url tmp
    arch="$(uname -m)"

    case "$arch" in
    x86_64) local -a candidates=("nvim-linux-x86_64" "nvim-linux64") ;;
    aarch64 | arm64) local -a candidates=("nvim-linux-arm64") ;;
    *)
        warn "未対応のCPUアーキテクチャのためNeovimを導入できません: $arch"
        return 1
        ;;
    esac

    tmp="$(mktemp -d)"
    for name in "${candidates[@]}"; do
        url="https://github.com/neovim/neovim/releases/latest/download/${name}.tar.gz"
        if curl -fsSL "$url" -o "$tmp/nvim.tar.gz"; then
            break
        fi
    done

    if [ ! -s "$tmp/nvim.tar.gz" ]; then
        warn "Neovimのtarballを取得できませんでした"
        rm -rf "$tmp"
        return 1
    fi

    mkdir -p "$HOME/.local/opt" "$HOME/.local/bin"
    tar -xzf "$tmp/nvim.tar.gz" -C "$HOME/.local/opt"
    rm -rf "$HOME/.local/opt/nvim"
    ln -sfn "$HOME/.local/opt/$name" "$HOME/.local/opt/nvim"
    ln -sfn "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
    rm -rf "$tmp"
    hash -r
    log "OK   neovim: $(nvim_version) (~/.local/bin/nvim)"
}

ensure_tree_sitter() {
    if command -v tree-sitter >/dev/null 2>&1; then
        log "OK   tree-sitter: $(tree-sitter --version 2>/dev/null | head -n 1)"
        return 0
    fi

    if [ "$DISTRO" = "arch" ]; then
        pkg_install tree-sitter-cli
    else
        # Debian系はパッケージが無いことが多いので cargo で ~/.local/bin に入れる
        if command -v cargo >/dev/null 2>&1; then
            info "tree-sitter-cli を cargo でインストール"
            if [ "$DRY_RUN" -eq 1 ]; then
                log "  (dry-run) cargo install --root \"$HOME/.local\" tree-sitter-cli"
            else
                cargo install --root "$HOME/.local" tree-sitter-cli ||
                    warn "tree-sitter-cli のインストールに失敗しました"
                hash -r
            fi
        else
            warn "cargo が無いため tree-sitter-cli をインストールできません"
        fi
    fi
}

ensure_deno() {
    if command -v deno >/dev/null 2>&1; then
        log "OK   deno: $(deno --version 2>/dev/null | head -n 1)"
        return 0
    fi

    if [ "$DISTRO" = "arch" ]; then
        pkg_install deno
        hash -r
    fi

    if command -v deno >/dev/null 2>&1; then
        log "OK   deno: $(deno --version 2>/dev/null | head -n 1)"
        return 0
    fi

    info "Deno公式インストーラを実行"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) curl -fsSL https://deno.land/install.sh | DENO_INSTALL=$HOME/.deno sh"
        return 0
    fi

    curl -fsSL https://deno.land/install.sh | DENO_INSTALL="$HOME/.deno" sh
    hash -r
}

install_nerd_font() {
    local dest="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
    local tmp
    tmp="$(mktemp -d)"
    mkdir -p "$dest"

    if curl -fsSL \
        "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" \
        -o "$tmp/JetBrainsMono.zip"; then
        unzip -qo "$tmp/JetBrainsMono.zip" -d "$dest"
        fc-cache -f "$dest" >/dev/null 2>&1 || true
        log "OK   JetBrainsMono Nerd Font を ${dest} にインストール"
    else
        warn "JetBrainsMono Nerd Font の取得に失敗しました"
    fi

    rm -rf "$tmp"
}

ensure_fonts() {
    if [ "$DISTRO" = "arch" ]; then
        pkg_install fontconfig noto-fonts-cjk noto-fonts-emoji ttf-jetbrains-mono-nerd
    else
        pkg_install fontconfig fonts-noto-cjk fonts-noto-color-emoji
    fi

    if command -v fc-list >/dev/null 2>&1 &&
        printf '%s\n' "$(font_families)" | grep -iF "JetBrainsMono Nerd Font" >/dev/null; then
        log "OK   JetBrainsMono Nerd Font"
        return 0
    fi

    warn "JetBrainsMono Nerd Font が見つからないため ~/.local/share/fonts に導入します"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) Nerd FontsのJetBrainsMono.zipを展開"
        return 0
    fi

    install_nerd_font
}

ensure_opencode() {
    if command -v opencode >/dev/null 2>&1; then
        log "OK   opencode: $(opencode --version 2>/dev/null | head -n 1)"
        return 0
    fi

    install_from_url "https://opencode.ai/install" bash -s -- --no-modify-path
    hash -r
}

ensure_herdr() {
    if command -v herdr >/dev/null 2>&1; then
        log "OK   herdr: $(herdr --version 2>/dev/null | head -n 1)"
        return 0
    fi

    install_from_url "https://herdr.dev/install.sh" sh
    hash -r
}

install_herdr_plugins() {
    if ! command -v herdr >/dev/null 2>&1; then
        warn "herdr が無いためプラグインのインストールをスキップします"
        return 0
    fi

    info "Herdrプラグインをインストール/更新"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "  (dry-run) $DOTFILES_DIR/herdr/install-plugins.sh"
        return 0
    fi

    "$DOTFILES_DIR/herdr/install-plugins.sh" ||
        warn "Herdrプラグインのインストールに失敗しました"
}

# ------------------------------------------------------------------------------
# 確認
# ------------------------------------------------------------------------------
# OKは緑、NGは赤で表示する
ok() { printf '%sOK%s   %s\n' "$C_BOLD_GREEN" "$C_RESET" "$*"; }
ng() {
    printf '%sNG%s   %s\n' "$C_BOLD_RED" "$C_RESET" "$*" >&2
    MISSING=1
}

need_cmd() {
    local label="$1"
    shift
    local c

    for c in "$@"; do
        if command -v "$c" >/dev/null 2>&1; then
            ok "$label ($c)"
            return 0
        fi
    done

    ng "$label ($* が見つかりません)"
}

need_optional_cmd() {
    local label="$1"
    shift
    local c

    for c in "$@"; do
        if command -v "$c" >/dev/null 2>&1; then
            ok "$label ($c)"
            return 0
        fi
    done

    warn "任意ツール未導入: $label ($*)"
}

# インストール済みフォントのfamily名一覧
font_families() {
    fc-list : family 2>/dev/null || true
}

check_font() {
    if command -v fc-list >/dev/null 2>&1 &&
        printf '%s\n' "$(font_families)" | grep -iF "$1" >/dev/null; then
        ok "font $1"
    else
        ng "font $1"
    fi
}

verify_all() {
    need_cmd "git" git
    need_cmd "curl" curl
    need_cmd "zsh" zsh
    need_cmd "zoxide" zoxide
    need_cmd "fzf" fzf
    need_cmd "eza" eza
    need_cmd "bat" bat batcat
    need_cmd "fd" fd fdfind
    need_cmd "ripgrep" rg

    # Neovimはバージョンも確認する
    if command -v nvim >/dev/null 2>&1; then
        if version_ge "$(nvim_version)" "$MIN_NVIM_VERSION"; then
            ok "neovim $(nvim_version)"
        else
            ng "neovim $(nvim_version) (${MIN_NVIM_VERSION}+ が必要)"
        fi
    else
        ng "neovim"
    fi

    need_cmd "tree-sitter" tree-sitter
    need_cmd "rust" rustc
    need_cmd "cargo" cargo
    need_cmd "make" make
    need_cmd "C compiler" cc gcc clang
    need_cmd "python" python3
    need_cmd "pip" pip3 pip
    need_cmd "imagemagick" magick convert
    need_cmd "java" java

    # Node.jsはメジャーバージョンも確認する
    if command -v node >/dev/null 2>&1; then
        local node_major
        node_major="$(node -v | sed 's/^v//' | cut -d. -f1)"
        if [ "$node_major" -ge "$MIN_NODE_MAJOR" ]; then
            ok "node $(node -v)"
        else
            ng "node $(node -v) (v${MIN_NODE_MAJOR}+ が必要)"
        fi
    else
        ng "node"
    fi

    need_cmd "npm" npm
    need_cmd "deno" deno

    need_cmd "tmux" tmux
    need_cmd "wl-copy" wl-copy
    need_cmd "ghostty" ghostty
    need_cmd "kitty" kitty
    need_cmd "fastfetch" fastfetch
    need_cmd "lazygit" lazygit

    need_cmd "opencode" opencode
    need_cmd "herdr" herdr

    check_font "Noto Sans CJK JP"
    check_font "Noto Color Emoji"
    check_font "JetBrainsMono Nerd Font"

    # HerdrプラグインとDiscord Webhookの設定状況
    if command -v herdr >/dev/null 2>&1; then
        local plugin_list
        plugin_list="$(herdr plugin list 2>/dev/null || true)"
        if grep -q "agent-discord-notify" <<<"$plugin_list"; then
            ok "herdr plugin dotfiles.agent-discord-notify"
        else
            ng "herdr plugin dotfiles.agent-discord-notify"
        fi

        local cfg
        cfg="$(herdr plugin config-dir dotfiles.agent-discord-notify 2>/dev/null || true)"
        if [ -n "$cfg" ] && [ -f "$cfg/.env" ] &&
            grep -qE '^DISCORD_WEBHOOK_URL=.+' "$cfg/.env" 2>/dev/null; then
            ok "Discord Webhook URL 設定済み"
        else
            warn "Discord Webhook URL は手動で設定してください: ${cfg:-?}/.env"
        fi
    fi

    if [ "$INSTALL_DESKTOP" -eq 1 ]; then
        need_cmd "hyprland" hyprland
        need_cmd "hyprpaper" hyprpaper
        need_cmd "hyprlock" hyprlock
        need_cmd "hypridle" hypridle
        # hyprsunsetはArchのパッケージで入れているため、Ubuntu/Debianでは任意扱い
        if [ "$DISTRO" = "arch" ]; then
            need_cmd "hyprsunset" hyprsunset
        else
            need_optional_cmd "hyprsunset" hyprsunset
        fi
        need_cmd "hyprshutdown" hyprshutdown
        need_cmd "waybar" waybar
        need_cmd "wlogout" wlogout
        need_cmd "swaync" swaync
        need_cmd "thunar" thunar
        need_cmd "fcitx5" fcitx5
        need_cmd "fcitx5-remote" fcitx5-remote
        need_cmd "grim" grim
        need_cmd "slurp" slurp
        need_cmd "zenity" zenity
        need_cmd "brightnessctl" brightnessctl
        need_cmd "playerctl" playerctl
        need_cmd "wpctl" wpctl
        need_cmd "nmcli" nmcli
        need_cmd "bluetoothctl" bluetoothctl
        need_cmd "bluetui" bluetui
        need_cmd "bottom" btm
        need_cmd "zscroll" zscroll
        need_cmd "canberra-gtk-play" canberra-gtk-play
        need_cmd "notify-send" notify-send
        need_cmd "vicinae" vicinae
        need_cmd "google-chrome" google-chrome-stable google-chrome
    fi

    if [ "$INSTALL_OPTIONAL" -eq 1 ]; then
        need_optional_cmd "tldr" tldr
        need_optional_cmd "rbenv" rbenv
    fi
}

print_manual_steps() {
    local cfg
    cfg="$(herdr plugin config-dir dotfiles.agent-discord-notify 2>/dev/null ||
        echo "$HOME/.config/herdr/plugins/config/dotfiles.agent-discord-notify")"

    log ""
    log "手動で必要なもの:"
    log "  - Discord Webhook URL（秘密情報）"
    log "      1. Discordで自分用サーバーと通知チャンネルを作る"
    log "      2. サーバー設定 → 連携サービス → Webhooks → 新しいWebhook"
    log "      3. 次のファイルに DISCORD_WEBHOOK_URL=... を書く"
    log "         $cfg/.env"
    log "  - Bizin Gothic NF（任意）: ~/.local/share/fonts に手動配置"
    log "  - UbuntuでGhostty/Google Chrome/Vicinaeを使う場合は別途リポジトリ追加が必要"
    log "  - 設定のsymlink作成: ./install.sh"
    log "  - シェル再起動: exec zsh"
}

# ------------------------------------------------------------------------------
# 確認のみ
# ------------------------------------------------------------------------------
if [ "$CHECK_ONLY" -eq 1 ]; then
    info "依存ツールを確認 (${PRETTY_NAME:-$DISTRO})"
    verify_all
    if [ "$MISSING" -eq 0 ]; then
        log "すべての依存が揃っています"
        exit 0
    fi
    warn "未導入の依存があります。./install_dependencies.sh で導入できます"
    exit 1
fi

# ------------------------------------------------------------------------------
# インストール開始
# ------------------------------------------------------------------------------
if [ "$DRY_RUN" -eq 0 ] && [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    log "${PRETTY_NAME:-$DISTRO} に依存ツールをインストールします（sudoを使用）"
    read -r -p "続行しますか? [y/N] " reply
    case "$reply" in
    [yY]*) ;;
    *)
        log "中止しました"
        exit 0
        ;;
    esac
fi

# Debian系はパッケージ一覧を先に更新する
if [ "$DISTRO" = "debian" ]; then
    apt_update_once
fi

# 1. 基本ツール
info "1/8 基本ツール"
if [ "$DISTRO" = "arch" ]; then
    pkg_install base-devel git curl wget unzip tar
else
    pkg_install git curl wget unzip tar build-essential
fi

# 2. Zsh
info "2/8 Zsh"
pkg_install zsh zoxide fzf eza bat fd ripgrep
if [ "$INSTALL_OPTIONAL" -eq 1 ]; then
    pkg_install tealdeer rbenv
fi

# 3. フォント
info "3/8 フォント"
ensure_fonts

# 4. Neovimと開発ツール
info "4/8 Neovimと開発ツール"
if [ "$DISTRO" = "arch" ]; then
    # Archではcargoはrustパッケージに含まれる
    pkg_install rust nodejs npm make gcc python python-pip imagemagick jdk-openjdk
else
    pkg_install rustc cargo nodejs npm make gcc python3 python3-pip imagemagick openjdk-21-jdk
fi
ensure_neovim
ensure_tree_sitter
ensure_deno

# 5. ターミナル
info "5/8 ターミナル"
pkg_install tmux wl-clipboard ghostty kitty fastfetch lazygit

# 6. アプリとHerdrプラグイン
info "6/8 OpenCode / Herdr"
ensure_opencode
ensure_herdr
install_herdr_plugins

# 7. デスクトップ環境
info "7/8 デスクトップ環境"
if [ "$INSTALL_DESKTOP" -eq 1 ]; then
    if [ "$DISTRO" = "arch" ]; then
        ensure_aur_helper
        pkg_install \
            hyprland hyprpaper hyprlock hypridle hyprsunset hyprshutdown \
            waybar swaync thunar \
            fcitx5 fcitx5-mozc fcitx5-gtk fcitx5-qt fcitx5-configtool \
            grim slurp zenity gtk4 python-gobject \
            brightnessctl playerctl \
            pipewire pipewire-pulse wireplumber \
            networkmanager bluez bluez-utils bluetui \
            bottom libcanberra libnotify xdg-desktop-portal-hyprland
        aur_install google-chrome vicinae-bin wlogout zscroll-git
    else
        pkg_install \
            hyprland hyprpaper hyprlock hypridle hyprshutdown \
            waybar wlogout swaync thunar \
            fcitx5 fcitx5-mozc fcitx5-gtk fcitx5-qt fcitx5-configtool \
            grim slurp zenity gir1.2-gtk-4.0 python3-gi \
            brightnessctl playerctl \
            pipewire wireplumber \
            network-manager bluez bluez-tools bottom \
            libcanberra-gtk3-module libnotify-bin \
            xdg-desktop-portal-hyprland
    fi
else
    log "スキップ (--no-desktop)"
fi

# 8. 確認
info "8/8 確認"
print_manual_steps

if [ "$DRY_RUN" -eq 1 ]; then
    log ""
    log "dry-run のため確認はスキップしました"
    exit 0
fi

verify_all

if [ "$MISSING" -eq 0 ]; then
    log "すべての依存が揃いました"
    exit 0
fi

warn "一部の依存が未導入です。上のNGを確認してください"
exit 1
