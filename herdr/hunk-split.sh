#!/usr/bin/env bash
# herdr の keybinding ctrl+alt+d（type="shell"）から呼ばれる。
#
# 起動元ペインの右に「縦分割（split_vertical 相当）」を作り、そこで hunk の
# ライブ差分ビューア（hunk diff --watch）を開く。
#
# 仕組み: 分割ペインの shell 環境に HERDR_PANE_CMD を注入するだけ。実際の起動は
# 新ペインの .zshrc フックが `exec hunk diff --watch` を行う（.zshrc 参照）。
# こうすることで「split → コマンド投入」のタイミング競合（shell 起動前に送ると
# 入力が失われる）を原理的に回避できる。exec 置換なので hunk を q で終えると
# その分割ペインは自動的に閉じる（＝さっと開いてさっと閉じる）。
#
# Mac / devbox（dotfiles-linux）で同一のファイル。jq や python3 に頼らないよう、
# 起動元ペインの情報は herdr が custom command に注入する環境変数から受け取る。
set -euo pipefail

# herdr 本体。custom command には HERDR_BIN_PATH が渡るので、PATH に依存しない。
HERDR="${HERDR_BIN_PATH:-herdr}"

# 起動元ペイン: type="shell" の custom command には HERDR_ACTIVE_PANE_ID /
# HERDR_ACTIVE_PANE_CWD が渡る（herdr 0.8.2: src/app/input/navigate.rs の
# custom_command_env）。プラグイン等から HERDR_PANE_ID 付きで呼ばれた場合はそちらを優先。
# どちらも無い場合は --current でサーバ側にフォーカス中ペインを解決させる。
split_args=(
  --direction right
  --focus
  --cwd "${HERDR_ACTIVE_PANE_CWD:-$PWD}"
  --env HERDR_PANE_CMD='hunk diff --watch'
)
src_pane="${HERDR_PANE_ID:-${HERDR_ACTIVE_PANE_ID:-}}"
if [[ -n "$src_pane" ]]; then
  split_args+=(--pane "$src_pane")
else
  split_args+=(--current)
fi

"$HERDR" pane split "${split_args[@]}" >/dev/null
