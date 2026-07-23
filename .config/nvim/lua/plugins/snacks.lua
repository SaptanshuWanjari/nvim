return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    picker = { enabled = true },
    image = { enabled = true },
  },

  config = function()
    local Snacks = require "snacks"

    -- Neovim ASCII art header
    local header = table.concat({
      "                                                                       ",
      "                                                                     ",
      "       ████ ██████           █████      ██                     ",
      "      ███████████             █████                             ",
      "      █████████ ███████████████████ ███   ███████████   ",
      "     █████████  ███    █████████████ █████ ██████████████   ",
      "    █████████ ██████████ █████████ █████ █████ ████ █████   ",
      "  ███████████ ███    ███ █████████ █████ █████ ████ █████  ",
      " ██████  █████████████████████ ████ █████ █████ ████ ██████ ",
      "                                                                       ",
      "                                                                       ",
      "                                                                       ",
    }, "\n")

    -- =====================
    -- Setup
    -- =====================
    Snacks.setup {
      bigfile = { enabled = false },
      dashboard = {
        enabled = true,
        width = 60,
        sections = {
          {
            {
              pane = 1,
              { section = "header" },
              { icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
              { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
              { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
              {
                section = "terminal",
                cmd = [[echo -e "  \u001b[35m$(printf '%.s─' {1..56})\u001b[0m"]],
                height = 1,
                padding = 0,
              },
              -- {
              --   section = "terminal",
              --   title = "Project TODOs",
              --   icon = "󰄬 ",
              --   cmd = [[rg --vimgrep "TODO:|FIXME:|HACK:" 2>/dev/null | head -n 5 | jq -R -r 'split(":") as $p | ($p[0] | split("/") | .[-2:] | join("/")) as $path | "  \u001b[35m \u001b[0m \u001b[36m" + $path + "\u001b[0m " + ($p[3:] | join(": ") | sub("^\\s+"; ""))' | cut -c 1-56 || echo "  No TODOs found"]],
              --   height = 6,
              --   padding = 1,
              --   ttl = 0,
              --   cache = false,
              -- },
            },
            {
              pane = 2,
              {
                section = "terminal",
                cmd = "colorscript -e square 2>/dev/null || echo ''",
                height = 8,
                padding = 1,
              },
              {
                section = "terminal",
                cmd = [[echo -e "\u001b[35m󱉭  Current Project: \u001b[0m\u001b[1m\u001b[36m$(basename $(git rev-parse --show-toplevel 2>/dev/null || pwd))\u001b[0m"]],
                height = 1,
                padding = 1,
                cache = false,
              },
              function()
                local in_git = Snacks.git.get_root() ~= nil
                local cmds = {
                  {
                    title = "oops",
                    cmd = "cowsay 'Not a git repo' 2>/dev/null || echo 'Not a git repo'",
                    icon = "¯\\_(ツ)_/¯",
                    height = 8,
                    cache = false,
                    ttl = 0,
                    enabled = not in_git,
                  },
                  {
                    title = "Notifications",
                    cmd = [[GH_FORCE_TTY=100% gh api "notifications?all=true" --jq '.[0:5] | .[] | (now - (.updated_at | fromdateiso8601)) as $d | (if $d < 3600 then "\(($d/60|floor))m" elif $d < 86400 then "\(($d/3600|floor))h" elif $d < 604800 then "\(($d/86400|floor))d" elif $d < 2592000 then "\(($d/604800|floor))w" else "\(($d/2592000|floor))mo" end) as $time | (if .unread then "\u001b[35m󰂚 \u001b[0m" else "   " end) + "\u001b[35m" + ($time + (" " * (3 - ($time|length)))) + "\u001b[0m \u001b[36m" + .repository.full_name + "\u001b[0m \u001b[35m→\u001b[0m " + .subject.title' 2>/dev/null | cut -c 1-56 || echo "  No notifications"]],
                    icon = "󰂚",
                    height = 5,
                  },
                  {
                    icon = " ",
                    title = "Git Status",
                    cmd = [[s=$(git diff --stat=40 --stat-graph-width=10 -B -M -C --color=always 2>/dev/null); if [ -z "$s" ]; then echo -e "  \u001b[32m󰄬 \u001b[0m \u001b[35mUp to date\u001b[0m"; else echo "$s"; fi]],
                    height = 8,
                  },
                  {
                    title = "Commits History",
                    cmd = [[git log --graph --all --color=always -n 5 --format='@%at@%s' 2>/dev/null | jq -R -r 'if contains("@") then split("@") as $parts | $parts[0] as $graph | ($parts[1]|tonumber) as $t | $parts[2] as $s | (now - $t) as $diff | (if $diff < 3600 then "\(($diff/60|floor))m" elif $diff < 86400 then "\(($diff/3600|floor))h" elif $diff < 604800 then "\(($diff/86400|floor))d" elif $diff < 2592000 then "\(($diff/604800|floor))w" else "\(($diff/2592000|floor))mo" end) as $time | $graph + "\u001b[35m" + ($time + (" " * (5 - ($time|length)))) + "\u001b[0m " + $s else . end' | cut -c 1-56]],
                    icon = "⎇ ",
                    height = 5,
                  },
                }
                return vim.tbl_map(
                  function(cmd)
                    return vim.tbl_extend("force", {
                      pane = 2,
                      section = "terminal",
                      enabled = in_git,
                      padding = 1,
                      cache = false,
                      ttl = 0,
                      indent = 2,
                    }, cmd)
                  end,
                  cmds
                )
              end,
            },
          },
        },
        preset = {
          header = header,
        },
      },
      explorer = { enabled = false },
      indent = { enabled = false },
      input = { enabled = false },

      notifier = {
        enabled = false,
        timeout = 3000,
      },

      picker = { enabled = true },
      quickfile = { enabled = false },
      scope = { enabled = false },
      scroll = { enabled = false },
      statuscolumn = { enabled = false },
      terminal = {
        start_insert = true,
        auto_insert = true,
      },
      words = { enabled = false },

      styles = {
        notification = {},
      },
    }
  end,
}
