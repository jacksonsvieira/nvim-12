-- plugins/treesitter.lua
vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter" } })

local M = {}

-- Configurações do treesitter
local treesitter_config = {
  ensure_installed = {
    "cpp",
    "c",
    "lua",
    "vim",
    "latex",
    "bash",
    "rust",
    "markdown",
    "regex",
    "python",
    "typescript",
  },
  -- Automatically install missing parsers when entering buffer
  auto_install = false, -- Turn this off to remove annoying message "all parsers are up-to-date"
  sync_install = false,
  indent = { enable = true },
  -- integration with autopairs.
  autopairs = { enable = true },
  highlight = {
    enable = true, -- false will disable the whole extension
    disable = { "help" }, -- list of language that will be disabled
    additional_vim_regex_highlighting = true,
  },
  incremental_selection = {
    enable = true,
    keymaps = {
      init_selection = "<ENTER>",
      node_incremental = "<ENTER>",
      scope_incremental = false,
      node_decremental = "<bs>",
    },
  },
  -- Text object are defined inside `nvim-treesitter-textobjects.lua` file
  textobjects = {
    enable = true,
  },
}

-- Função para executar TSUpdate
function M.run_ts_update()
  vim.cmd("TSUpdate")
end

-- Função de setup do treesitter
function M.setup_treesitter()
  local ok, treesitter = pcall(require, "nvim-treesitter.configs")
  if not ok then
    vim.notify("nvim-treesitter not found!", vim.log.levels.ERROR)
    return false
  end

  treesitter.setup(treesitter_config)
  return true
end

-- -- This execute TSUpdate after neovim initialization
-- -- I'm turning this off to remove the annoying "All parsers are up-to-date!" notification
-- vim.api.nvim_create_autocmd("VimEnter", {
--   desc = "Run TSUpdate after startup",
--   callback = function()
--     -- Delay para garantir que tudo carregou
--     vim.defer_fn(function()
--       pcall(M.run_ts_update)
--     end, 100)
--   end,
--   once = true,
-- })

-- Configurar treesitter quando arquivos são abertos (equivalente ao event)
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  desc = "Setup treesitter on buffer enter",
  callback = function()
    M.setup_treesitter()
  end,
  once = true, -- Só precisa executar uma vez
})

return M
