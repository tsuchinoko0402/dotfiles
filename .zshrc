#=============================
# zshrc - 対話シェルで読み込まれる
# プラグイン、設定、エイリアス、プロンプト設定をここに配置
#=============================

#=============================
# herdr（opt-in 起動）
#=============================
# 自動起動はしない。必要なタブで h を打つ。
# exec しないので detach（prefix+q）でシェルに戻り、タブを他の用途に使い回せる。
# HERDR_* のチェックは herdr ペイン内シェルでの入れ子起動（無限ネスト）防止
if [[ -o interactive ]] && [[ -z "$HERDR_ENV$HERDR_PANE_ID$HERDR_SOCKET_PATH" ]]; then
    alias h='herdr'
fi

#=============================
# herdr 分割ペインでの単発コマンド起動
#=============================
# `herdr pane split --env HERDR_PANE_CMD='...'` で作られたペインでは、その 1 コマンドを
# exec で起動する（hunk レビューペイン等。hunk-split.sh から利用）。exec 置換なので
# コマンド終了（hunk なら q）でそのペインが自動クローズする。zplug 等の読み込みより
# 前に置き、即起動・不要な初期化の回避を狙う。
if [[ -o interactive && -n "$HERDR_PANE_CMD" ]]; then
    _herdr_pane_cmd=(${(z)HERDR_PANE_CMD})
    unset HERDR_PANE_CMD
    exec "${_herdr_pane_cmd[@]}"
fi

#=============================
# zplug プラグイン管理（高速化対応）
#=============================
# zplugの初期化（環境変数は.zshenvで設定済み。未設定時はフォールバック）
: ${ZPLUG_HOME:=/opt/homebrew/opt/zplug}
if [[ -f $ZPLUG_HOME/init.zsh ]]; then
    source $ZPLUG_HOME/init.zsh

    # プラグインの定義（遅延読み込みで高速化）
    # 構文のハイライト(https://github.com/zsh-users/zsh-syntax-highlighting)
    zplug "zsh-users/zsh-syntax-highlighting", defer:2
    # 過去に入力したコマンドの履歴が灰色のサジェストで出る
    zplug "zsh-users/zsh-autosuggestions", defer:2
    # コマンド入力途中で上下キー押したときの過去履歴がいい感じに出るようになる
    zplug "zsh-users/zsh-history-substring-search", defer:1
    # 補完強化
    zplug "zsh-users/zsh-completions", defer:1
    # 256色表示にする
    zplug "chrissicool/zsh-256color", defer:1

    # 未インストールのプラグインをインストール（非対話モード）
    if ! zplug check; then
        zplug install
    fi

    # 高速読み込み（verboseモードを無効化）
    zplug load
else
    echo "zplug not found. Please install zplug with: brew install zplug"
fi

#=============================
# 自動補完（高速化対応）
#=============================
[[ -d /opt/homebrew/share/zsh-completions ]] && fpath=(/opt/homebrew/share/zsh-completions $fpath)

autoload -Uz compinit

# 補完キャッシュを利用して起動を高速化（24時間以上経過または未生成時のみフルチェック）
() {
    setopt local_options extended_glob
    local zcompdump="$HOME/.zcompdump"
    local -a stale=(${zcompdump}(#qN.mh+24))
    if [[ ! -f "$zcompdump" ]] || (( ${#stale} )); then
        compinit -u -d "$zcompdump"
    else
        compinit -C -d "$zcompdump"
    fi
}

# 補完のスタイル設定
zstyle ':completion:*:default' menu select=1
# 補完候補をキャッシュする
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path ~/.zsh_cache
# 大文字小文字を区別しない
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
# 補完候補に色をつける
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

#=============================
# シェルオプション
#=============================
# ヒストリファイル設定（/etc/zshrc の既定値で上書きされないよう .zshrc で設定）
export HISTSIZE=10000
export SAVEHIST=10000
export HISTFILE="$HOME/.zsh_history"

# 日本語ファイル名を表示可能にする
setopt print_eight_bit
# beep を無効にする
setopt no_beep
# フローコントロールを無効にする
setopt no_flow_control
# '#' 以降をコメントとして扱う
setopt interactive_comments
# ディレクトリ名だけでcdする
setopt auto_cd
# 重複したディレクトリを追加しない
setopt pushd_ignore_dups
# 同時に起動したzshの間でヒストリを共有する
setopt share_history
# 同じコマンドをヒストリに残さない
setopt hist_ignore_all_dups
# スペースから始まるコマンド行はヒストリに残さない
setopt hist_ignore_space
# ヒストリに保存するときに余分なスペースを削除する
setopt hist_reduce_blanks
# 高機能なワイルドカード展開を使用する
setopt extended_glob

#=============================
# キーバインド
#=============================
# ^R で履歴検索をするときに * でワイルドカードを使用出来るようにする
bindkey '^R' history-incremental-pattern-search-backward

# Emacs ライクな操作を有効にする（文字入力中に Ctrl-F,B でカーソル移動など）
bindkey -e

#=============================
# エイリアス
#=============================
# 基本コマンドのセーフティ
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -p'

# sudo の後のコマンドでエイリアスを有効にする
alias sudo='sudo '

# グローバルエイリアス
alias -g L='| less'
alias -g G='| grep'

# エディター
alias vim='nvim'

# lsd を ls の代わりに使う
alias ls='lsd'
alias ll='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

#=============================
# プロンプト設定
#=============================
# Starship プロンプト初期化
if [[ "$TERM" != "dumb" ]] && command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

#=============================
# PATH最終調整（Homebrew優先確保）
#=============================
# /etc/zprofile 等が PATH を並べ替えた後、Homebrew パスをシステムパスより優先に配置する
path_cleanup() {
    local new_path="/opt/homebrew/bin:/opt/homebrew/sbin"
    local remaining_path
    remaining_path="$(echo "$PATH" | tr ':' '\n' | grep -v '^/opt/homebrew/bin$' | grep -v '^/opt/homebrew/sbin$' | tr '\n' ':' | sed 's/:$//')"
    echo "${new_path}:${remaining_path}"
}
export PATH="$(path_cleanup)"
unset -f path_cleanup

# Google Cloud SDK
if [[ -f '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc' ]]; then
    source '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc'
fi
if [[ -f '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc' ]]; then
    source '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc'
fi

# Obsidian CLI
if [[ -d "/Applications/Obsidian.app/Contents/MacOS" ]]; then
    export PATH="$PATH:/Applications/Obsidian.app/Contents/MacOS"
fi

# Antigravity IDE
if [[ -d "$HOME/.antigravity-ide/antigravity-ide/bin" ]]; then
    export PATH="$PATH:$HOME/.antigravity-ide/antigravity-ide/bin"
fi

#=============================
# mise（対話シェル用アクティブ化）
#=============================
# Homebrew 版 python/node 等に上書きされないよう path_cleanup の後で有効化する
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
    eval "$("$HOME/.local/bin/mise" activate zsh)"
fi

#=============================
# マシン固有の設定（追跡しない）
#=============================
if [[ -f ~/.zshrc.local ]]; then
    source ~/.zshrc.local
fi
