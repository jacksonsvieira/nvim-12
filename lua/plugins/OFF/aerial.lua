vim.pack.add({ { src = "https://github.com/stevearc/aerial.nvim" } })

local aerial = require("aerial") -- import aerial
-- setup autopairs
aerial.setup({
  -- attach_mode = "global",
  backends = { "lsp", "treesitter", "markdown" },
  show_guides = true,
  filter_kind = false, -- If false display all symbols.
  guides = {
    mid_item = "├ ",
    last_item = "└ ",
  },
  layout = {
    min_width = 28,
    default_direction = "prefer_left",
  },
  on_attach = function(bufnr)
    -- Default: jump forwards/backwards with '{' and '}'
    -- vim.keymap.set("n", "{", "<cmd>AerialPrev<cr>", { buffer = bufnr, desc = "Jump backwards in Aerial" })
    -- vim.keymap.set("n", "}", "<cmd>AerialNext<cr>", { buffer = bufnr, desc = "Jump forwards in Aerial" })
    vim.keymap.set(
      "n",
      "<leader>ls",
      "<cmd>AerialToggle<cr>",
      { buffer = bufnr, desc = "Open panel w/ [s]ymbols outline" }
    )
  end,
})
