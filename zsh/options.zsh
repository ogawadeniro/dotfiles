# ==============================================================================
# シェルオプション設定
# ==============================================================================

# -- history --
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt EXTENDED_HISTORY    # 履歴に時刻を保存
setopt HIST_REDUCE_BLANKS  # 余分な空白を履歴から除去
setopt HIST_FCNTL_LOCK     # 複数シェルの同時書き込みで壊れないように

# -- 動作 --
setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT

# vi-mode の Esc 復帰を速くする（デフォルト 40 = 400ms）
KEYTIMEOUT=1

# cdでディレクトリスタックを自動更新（重複なし・表示なし）
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# -- completion --
setopt GLOB_DOTS
