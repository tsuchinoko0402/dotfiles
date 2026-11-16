return {
  'nvim-telescope/telescope.nvim',
  version = '*',
  dependencies = { 
    'nvim-lua/plenary.nvim',
    { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    -- アイコンを表示したい場合は以下も追加（任意）
    'nvim-tree/nvim-web-devicons',
  },
  keys = {
    { '<leader>ff', function() require('telescope.builtin').find_files() end, desc = 'Telescope find files' },
    { '<leader>fg', function() require('telescope.builtin').live_grep() end,  desc = 'Telescope live grep' },
    { '<leader>fb', function() require('telescope.builtin').buffers() end,   desc = 'Telescope buffers' },
    { '<leader>fh', function() require('telescope.builtin').help_tags() end, desc = 'Telescope help tags' },
  },
}
