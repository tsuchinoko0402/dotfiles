# Neovim 設定

`<leader>` = スペースキー

## キーマップ一覧

### ウィンドウ・分割

| キー | 動作 |
|------|------|
| `<leader>\|` | 縦分割 |
| `<leader>-` | 横分割 |
| `<C-h>` | 左ウィンドウへ移動 |
| `<C-j>` | 下ウィンドウへ移動 |
| `<C-k>` | 上ウィンドウへ移動 |
| `<C-l>` | 右ウィンドウへ移動 |

### バッファ

| キー | 動作 |
|------|------|
| `<C-f>` | 次のバッファへ |
| `<C-b>` | 前のバッファへ |
| `<leader>x` | バッファを削除 |

### Neo-tree（ファイルツリー）

| キー | 動作 |
|------|------|
| `<C-n>` | ツリーの表示/非表示 |
| `<leader>n` | 現在のファイルをツリーで表示 |
| `<leader>b` | バッファ一覧をフロートで表示 |
| `<leader>.` | 親ディレクトリへ移動（ツリー内） |

### Telescope（ファジーファインダー）

| キー | 動作 |
|------|------|
| `<leader>ff` | ファイル検索 |
| `<leader>fg` | ライブ grep（テキスト全文検索） |
| `<leader>fb` | バッファ一覧 |
| `<leader>fh` | ヘルプタグ検索 |

### LSP（言語サーバー）

LSP サーバーが attach されているバッファでのみ有効。

| キー | 動作 |
|------|------|
| `gd` | 定義へ移動 |
| `gD` | 宣言へ移動 |
| `gr` | 参照一覧 |
| `gi` | 実装へ移動 |
| `K` | ホバー情報 |
| `<leader>rn` | リネーム |
| `<leader>ca` | コードアクション（n / v） |
| `<leader>f` | フォーマット |
| `[d` | 前の診断へ移動 |
| `]d` | 次の診断へ移動 |
| `<leader>e` | 診断詳細を表示 |

### LSP 補完（native、autotrigger 有効）

| キー | 動作 |
|------|------|
| `<C-n>` | 次の候補 |
| `<C-p>` | 前の候補 |
| `<C-y>` | 候補を確定 |
| `<C-e>` | 補完を閉じる |

---

## LSP セットアップ（初回のみ）

Neovim 0.11+ の native LSP を使用。以下のサーバーを事前インストール。

```bash
# Go
go install golang.org/x/tools/gopls@latest

# Python
pip install pyright

# TypeScript / React
npm install -g typescript typescript-language-server

# Shell script
npm install -g bash-language-server
```

アタッチ状況の確認:

```
:LspInfo
```
