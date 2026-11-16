#=============================
# zlogin - ログインシェルの最後に読み込まれる
# ログイン完了後の最終処理をここに配置
#=============================

#=============================
# 開発環境の状態確認（高速化対応）
#=============================
# ログイン時に簡潔に開発環境の情報を表示（キャッシュ利用）
() {
    local env_cache="$HOME/.zsh_env_info_cache"
    local should_update=false

    # キャッシュが存在しないか、1時間以上古い場合は更新
    if [[ ! -f "$env_cache" ]] || [[ $(find "$env_cache" -mmin +60 2>/dev/null) ]]; then
        should_update=true
    fi

    if [[ "$should_update" == "true" ]]; then
        # バックグラウンドで環境情報を更新
        {
            local info=""
            # Python環境
            if command -v python3 >/dev/null 2>&1; then
                info+="🐍 Python: $(python3 --version 2>/dev/null | awk '{print $2}') "
            fi
            # Node.js環境
            if command -v node >/dev/null 2>&1; then
                info+="📦 Node: $(node --version 2>/dev/null) "
            fi
            # Go環境
            if command -v go >/dev/null 2>&1; then
                info+="🐹 Go: $(go version 2>/dev/null | awk '{print $3}' | sed 's/go//') "
            fi
            echo "$info" > "$env_cache"
        } &
    fi

    # キャッシュが存在する場合は即座に表示
    if [[ -f "$env_cache" ]]; then
        cat "$env_cache"
        echo ""
    fi
} 2>/dev/null

#=============================
# 有用な情報表示
#=============================
# カレントディレクトリがgitリポジトリの場合、最新コミット情報を表示
if git rev-parse --git-dir >/dev/null 2>&1; then
    printf "📝 Latest: %s\n" "$(git log -1 --pretty=format:'%h %s (%cr)' 2>/dev/null)"
fi

#=============================
# バックグラウンドメンテナンス
#=============================
# 定期的なHomebrew更新チェック（週1回、バックグラウンド実行）
if command -v brew >/dev/null 2>&1; then
    () {
        local brew_update_marker="$HOME/.brew_last_update_check"
        # 7日以上経過している場合のみ更新チェック
        if [[ ! -f "$brew_update_marker" ]] || [[ $(find "$brew_update_marker" -mtime +7 2>/dev/null) ]]; then
            # バックグラウンドで更新チェック（出力を抑制）
            (brew update >/dev/null 2>&1 && touch "$brew_update_marker") &
        fi
    }
fi
