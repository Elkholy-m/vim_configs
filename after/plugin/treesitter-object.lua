require'nvim-treesitter.configs'.setup {
  textobjects = {
    select = {
      enable = true,
      lookahead = true,
      keymaps = {
        ["il"] = "@loop.inner",
        ["af"] = "@function.outer",
        ["if"] = "@function.inner",
        ["ac"] = "@class.outer",
        ["ic"] = { query = "@class.inner", desc = "Select inner part of a class region" },
        ["aa"] = "@parameter.outer", -- 'a' for argument/parameter
        ["ia"] = "@parameter.inner",
        ["ai"] = "@conditional.outer", -- 'i' for info/if-statement
        ["ii"] = "@conditional.inner",
        ["al"] = "@loop.outer",        -- 'l' for loop
      },
      selection_modes = {
        ['@parameter.outer'] = 'v', -- charwise
        ['@function.outer'] = 'V', -- linewise
        ['@class.outer'] = 'V', -- blockwise
      },
      include_surrounding_whitespace = false,
    },
  },
}
