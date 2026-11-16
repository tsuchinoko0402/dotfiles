return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- アイコン用
    "MunifTanjim/nui.nvim",
  },
  keys = {
    { "<C-n>", "<cmd>Neotree toggle<CR>", desc = "NeoTree toggle", mode = "n" },
    -- 注意: <C-m> は端末では Enter と同一コードのため使わない
    { "<leader>n", "<cmd>Neotree reveal<CR>", desc = "NeoTree reveal", mode = "n" },
    { "<leader>b", "<cmd>Neotree float buffers<CR>", desc = "NeoTree buffers (float)", mode = "n" },
  },
  -- opts と config の併記は不可（config を書くと opts が無視される）ため opts に一本化
  opts = {
    window = {
      position = "left", -- ツリーの表示位置
      width = 30,
    },
    filesystem = {
      follow_current_file = { enabled = true }, -- カレントのファイルを自動選択（v3 は table 形式）
      filtered_items = {
        visible = true, -- 隠しファイルも表示
        hide_dotfiles = false,
        hide_gitignored = false,
      },
      window = {
        mappings = {
          ["<leader>."] = "navigate_up",
        },
      },
    },
  },
}
