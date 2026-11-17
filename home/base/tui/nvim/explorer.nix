# 搜索与文件管理：snacks-nvim 全家桶（explorer / picker / dashboard）。
# 替代原 telescope + fzf-native、nvim-tree、alpha dashboard。
# 键位保持原设计前缀：<leader>e*（explorer）、<leader>f*（find）。
{ mkKeymapd, ... }: {
  utility.snacks-nvim = {
    enable = true;
    setupOpts = {
      explorer = {
        enable = true;
        auto_close = true;
        replace_netrw = true;
      };

      bigfile.enabled = true;

      picker = {
        enabled = true;
        layouts = {
          default = {
            layout = {
              box = "horizontal";
              width = 0.8;
              min_width = 60;
              height = 0.8;
              border = "rounded";
              title = "{title} {live} {flags}";
              title_pos = "center";
            };
          };
        };
      };

      dashboard = {
        enabled = true;
        sections = [
          { section = "header"; }
          {
            icon = "󰈞 ";
            title = "";
            section = "keys";
            indent = 2;
            padding = 1;
          }
        ];
        preset = {
          keys = [
            {
              icon = "󰈞 ";
              key = "f";
              desc = "Find File";
              action = ":lua Snacks.picker.smart()";
            }
            {
              icon = " ";
              key = "e";
              desc = "New File";
              action = ":enew";
            }
            {
              icon = "󰁯 ";
              key = "w";
              desc = "Restore Session";
              action = ":SessionRestore";
            }
            {
              icon = " ";
              key = "s";
              desc = "Find Word";
              action = ":lua Snacks.picker.grep()";
            }
            {
              icon = "󰿔 ";
              key = "q";
              desc = "Quit";
              action = ":qa";
            }
          ];
          header = ''
            █████   █████
            ▒▒███   ▒▒███
             ▒███    ▒███   █████   ██████  ████████   ██████  ████████
             ▒███    ▒███  ███▒▒   ███▒▒███▒▒███▒▒███ ███▒▒███▒▒███▒▒███
             ▒███   ███  ▒█████ ▒███████  ▒███ ▒███▒███████  ▒███ ▒▒▒
              ▒▒▒█████▒    ▒▒▒▒███▒███▒▒▒   ▒███ ▒███▒███▒▒▒   ▒███
                ▒▒███      ██████ ▒▒██████  ▒███████ ▒▒██████  █████
                 ▒▒▒      ▒▒▒▒▒▒   ▒▒▒▒▒▒   ▒███▒▒▒   ▒▒▒▒▒▒  ▒▒▒▒▒▒
                                          ▒███
                                          █████
                                         ▒▒▒▒▒
          '';
        };
      };
    };
  };

  keymaps = [
    # ====================== File Explorer（文件树，原 nvim-tree 键位）======================
    (mkKeymapd [ "n" ] "<leader>ee" ":lua Snacks.explorer()<CR>" "切换文件树显示")
    (mkKeymapd [ "n" ] "<leader>ef" ":lua Snacks.explorer({ auto_jump = true })<CR>" "在文件树中定位当前文件")
    (mkKeymapd [ "n" ] "<leader>ec"
      ":lua Snacks.explorer({ win = { input = { keys = { ['h'] = 'explorer_up' } } } })<CR>"
      "折叠/进入上级目录"
    )
    (mkKeymapd [ "n" ] "<leader>er" ":lua Snacks.explorer()<CR>" "刷新文件树")

    # ====================== Search / Picker（原 Telescope 键位）======================
    (mkKeymapd [ "n" ] "<leader>ff" "<cmd>lua Snacks.picker.files()<CR>" "模糊查找当前目录下的文件")
    (mkKeymapd [ "n" ] "<leader>fo" "<cmd>lua Snacks.picker.recent()<CR>" "查找最近打开的文件")
    (mkKeymapd [ "n" ] "<leader>fs" "<cmd>lua Snacks.picker.grep()<CR>" "在当前目录中搜索字符串")
    (mkKeymapd [ "n" ] "<leader>fc" "<cmd>lua Snacks.picker.grep_word()<CR>" "搜索光标下的字符串")
    (mkKeymapd [ "n" ] "<leader>ft" "<cmd>TodoTrouble<CR>" "查找待办事项（TODO）")
  ];
}
