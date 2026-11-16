#=============================
# zshenv - 全てのzshセッション（ログイン/非ログイン、対話/非対話）で読み込まれる
# 環境変数とPATHの基本設定をここに配置
#=============================

# ロケール
export LANG="${LANG:-ja_JP.UTF-8}"

#=============================
# PATH の基本設定
#=============================
# PATHをクリーンに初期化してHomebrew優先順序で設定
unset PATH

# Homebrewを最優先に配置
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin"

# システムパスを後に追加
export PATH="$PATH:/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin:$HOME/.local/bin:$HOME/bin"

#=============================
# 基本的な環境変数
#=============================
# Rust (cargo)
[[ -s "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# Go
export GOPATH="$HOME/go"
export GOBIN="$GOPATH/bin"
export PATH="$PATH:$GOBIN"

# MySQL Client
if [[ -d "/opt/homebrew/opt/mysql-client" ]]; then
    export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
    export LDFLAGS="-L/opt/homebrew/opt/mysql-client/lib${LDFLAGS:+ $LDFLAGS}"
    export CPPFLAGS="-I/opt/homebrew/opt/mysql-client/include${CPPFLAGS:+ $CPPFLAGS}"
    export PKG_CONFIG_PATH="/opt/homebrew/opt/mysql-client/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
fi

# Docker (Colima 起動時のみソケットを向ける)
if [[ -S "$HOME/.colima/docker.sock" ]]; then
    export DOCKER_HOST="unix://$HOME/.colima/docker.sock"
fi

# Python関連
export PYTHONSTARTUP="$HOME/.pythonstartup"

# mise（非対話シェル・IDE等でも管理ツールを使えるよう shims を有効化）
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh --shims)"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
    eval "$("$HOME/.local/bin/mise" activate zsh --shims)"
fi

# PATHの重複除去と最適化
typeset -U path PATH

#=============================
# 高速化設定
#=============================
# 補完システムの高速化用ディレクトリ作成
[[ ! -d "$HOME/.zsh_cache" ]] && mkdir -p "$HOME/.zsh_cache"

#=============================
# GitHub CLI 環境変数（キャッシュ利用で高速化・同期フォールバック付き）
#=============================
if command -v gh >/dev/null 2>&1; then
    () {
        local gh_cache="$HOME/.gh_token_cache"
        local gh_user_cache="$HOME/.gh_user_cache"

        # キャッシュが存在して新しい場合は即座に読み込み
        if [[ -f "$gh_cache" ]] && [[ ! $(find "$gh_cache" -mmin +60 2>/dev/null) ]]; then
            export GITHUB_TOKEN="$(<"$gh_cache")"
        else
            local token
            token="$(gh auth token 2>/dev/null)"
            if [[ -n "$token" ]]; then
                export GITHUB_TOKEN="$token"
                echo "$token" > "$gh_cache" &
            fi
        fi

        if [[ -f "$gh_user_cache" ]] && [[ ! $(find "$gh_user_cache" -mtime +1 2>/dev/null) ]]; then
            export GITHUB_USER="$(<"$gh_user_cache")"
        else
            local user
            user="$(gh api user --jq '.login' 2>/dev/null)"
            if [[ -n "$user" ]]; then
                export GITHUB_USER="$user"
                echo "$user" > "$gh_user_cache" &
            fi
        fi
    }
fi

#=============================
# zplug環境変数（.zshrcで使用）
#=============================
export ZPLUG_HOME=/opt/homebrew/opt/zplug

#=============================
# マシン固有の環境変数（追跡しない）
#=============================
if [[ -f ~/.zshenv.local ]]; then
    source ~/.zshenv.local
fi
