return {
  {
    "AstroNvim/astrocore",
    init = function()
      require("core.shadcn_cli").setup_commands()
    end,
    keys = {
      {
        "<leader>ca",
        function()
          require("core.shadcn_cli").add_prompt()
        end,
        desc = "shadcn add (prompt)",
      },
      {
        "<leader>cA",
        ":ShadcnAdd ",
        desc = "shadcn add (args)",
      },
      {
        "<leader>cI",
        function()
          require("core.shadcn_cli").init(true)
        end,
        desc = "shadcn init -y",
      },
    },
  },
}
