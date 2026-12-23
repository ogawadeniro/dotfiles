# ~/.zshenv
# . "$HOME/.cargo/env"

# -- XDBベースディレクトリ
# config, cache, data の配置を集中化
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# -- エディタ
# gitやcrontabで使われるデフォルトエディタを設定
export EDITOR="nvim"
export VISUAL="nvim"

# PATH の重複を排除
typeset -U path PATH

# -- PATH
# ユーザローカルのバイナリやスクリプトのパス設定
export PATH="$HOME/.local/bin:$PATH"
# opencode のパスがあれば追加
if [[ -d "$HOME/.opencode/bin" ]]; then
    export PATH="$HOME/.opencode/bin:$PATH"
fi

# -- 秘密情報（dotfiles 管理外）
# ~/work/scripts/*_env.sh を読み込む（ファイルは chmod 600 にしておく）
for f in "$HOME/work/scripts"/*_env.sh(N); do
    source "$f"
done
unset f
