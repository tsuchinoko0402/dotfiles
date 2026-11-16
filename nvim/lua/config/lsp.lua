vim.lsp.enable({ "gopls", "pyright", "ts_ls", "bashls" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    -- ナビゲーション
    map("n", "gd", vim.lsp.buf.definition, "定義へ移動")
    map("n", "gD", vim.lsp.buf.declaration, "宣言へ移動")
    map("n", "gr", vim.lsp.buf.references, "参照一覧")
    map("n", "gi", vim.lsp.buf.implementation, "実装へ移動")
    map("n", "K", vim.lsp.buf.hover, "ホバー情報")

    -- 編集
    map("n", "<leader>rn", vim.lsp.buf.rename, "リネーム")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "コードアクション")
    map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, "フォーマット")

    -- 診断（goto_prev/goto_next は 0.11 で deprecated のため jump を使用）
    map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "前の診断")
    map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "次の診断")
    map("n", "<leader>e", vim.diagnostic.open_float, "診断詳細")

    -- Native LSP 補完を有効化 (Neovim 0.11+)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, args.data.client_id, bufnr, { autotrigger = true })
    end
  end,
})

-- 診断表示の設定
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
})
