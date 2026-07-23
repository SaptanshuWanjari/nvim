return {
  {
    "luukvbaal/statuscol.nvim",
    event = "VeryLazy",
    config = function()
      local builtin = require "statuscol.builtin"
      require("statuscol").setup {
        setopt = true,
        relculright = true,
        ft_ignore = { "neo-tree" },
        segments = {
          {
            sign = { namespace = { "diagnostic/signs" }, maxwidth = 1, auto = true },
            click = "v:lua.ScSa",
          },
          {
            text = { builtin.lnumfunc, " " },
            condition = { true, builtin.not_empty },
            click = "v:lua.ScLa",
          },
          {
            sign = { namespace = { "gitsigns" }, maxwidth = 1, colwidth = 1, auto = false, fillchar = "│" },
            click = "v:lua.ScSa",
          },
          {
            text = { builtin.foldfunc, " " },
            condition = { true, builtin.not_empty },
            click = "v:lua.ScFa",
          },
        },
      }
    end,
  },
}
