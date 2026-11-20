# 搜索与文件管理：snacks-nvim 全家桶（explorer / picker / dashboard）。
# 替代原 telescope + fzf-native、nvim-tree、alpha dashboard。
# 键位保持原设计前缀：<leader>e*（explorer）、<leader>f*（find）。
{
  lib,
  mkKeymapd,
  ...
}: let
  inherit (lib.generators) mkLuaInline;
in {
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

        # 文件已在当前 tab 某窗口打开时，直接复用该窗口（不重复开）。
        jump.reuse_win = true;

        # ===== Smart Open（nvim-tree 式打开体验，方案出自 snacks Discussion #2758）=====
        # 陷阱：不能通过 sources.explorer.confirm 覆盖 —— explorer 源的 config 回调
        # （snacks/picker/source/explorer.lua M.setup）在用户配置合并之后强制把
        # actions.confirm 重置回内置实现，用户 confirm 会被静默丢弃。
        # 正确做法：定义新 action（smart_open）并替换键位绑定。
        sources.explorer = {
          # 智能打开：目录 → 内置 confirm（展开/折叠）；文件 → pick_win + jump 链。
          # pick_win（picker/util/init.lua:447）当前 tab 仅 1 个非 snacks 窗口时
          # 静默直达；2+ 窗口时浮出 asdfghjkl 字母标签，选中的窗口被新文件覆盖。
          # 用户取消字母选择（返回 true）时不打开任何文件。
          actions.smart_open = mkLuaInline ''
             function(picker, item)
               if not item then
                 return
               end
               if not item.dir then
                 local ok = picker:action({ "pick_win", "jump" })
                 if ok then
                   return
                 end
                 return
               end
               picker:action("confirm")
             end
          '';

          # 键位替换（仅 explorer 源内生效，不影响其他 picker）：
          # input 窗口 <CR>（默认 confirm）、list 窗口 <CR> 与 l（默认均为 confirm）。
          win = {
            input.keys."<CR>" = {
              "@1" = "smart_open";
              mode = [ "n" "i" ];
            };
            list.keys = {
              "<CR>" = "smart_open";
              "l" = "smart_open";
            };
          };
        };

        # 全局动态注入项目根目录：每次创建 Picker 时执行（见 snacks
        # picker/config/init.lua 的 config 回调链），仅当调用方未显式
        # 传 cwd 时生效。根检测逻辑在 chenhun.project_root 模块
        # （git → lsp → markers → cwd），与 Picker 解耦。
        config = lib.generators.mkLuaInline ''
          function(opts)
            if not opts.cwd then
              local ok, root = pcall(function()
                return require("chenhun.project_root").get_project_root()
              end)

              if ok and root then
                opts.cwd = root
              end
            end

            return opts
          end
        '';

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
          {section = "header";}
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
    (mkKeymapd ["n"] "<leader>ee" ":lua Snacks.explorer()<CR>" "切换文件树显示")
    (mkKeymapd ["n"] "<leader>ef" ":lua Snacks.explorer({ auto_jump = true })<CR>" "在文件树中定位当前文件")
    (
      mkKeymapd ["n"] "<leader>ec"
      ":lua Snacks.explorer({ win = { input = { keys = { ['h'] = 'explorer_up' } } } })<CR>"
      "折叠/进入上级目录"
    )
    (mkKeymapd ["n"] "<leader>er" ":lua Snacks.explorer()<CR>" "刷新文件树")

    # ====================== Search / Picker（原 Telescope 键位）======================
    (mkKeymapd ["n"] "<leader>ff" "<cmd>lua Snacks.picker.files()<CR>" "模糊查找当前目录下的文件")
    (mkKeymapd ["n"] "<leader>fo" "<cmd>lua Snacks.picker.recent()<CR>" "查找最近打开的文件")
    (mkKeymapd ["n"] "<leader>fs" "<cmd>lua Snacks.picker.grep()<CR>" "在当前目录中搜索字符串")
    (mkKeymapd ["n"] "<leader>fc" "<cmd>lua Snacks.picker.grep_word()<CR>" "搜索光标下的字符串")
    (mkKeymapd ["n"] "<leader>ft" "<cmd>TodoTrouble<CR>" "查找待办事项（TODO）")
  ];
}
