# Catppuccin Mocha 主题：默认配置，无定制高亮。
# 旧的 TokyoNight UI Design System（浮窗/彩虹/WhichKey 等 200+ 行定制）已移除，
# 历史版本见 git（commit 2e9a869 之前）。
#
# 保留的最小自定义组：IndentGuide1..7 / IndentScopeCyan / MiniIndentscopeSymbol /
# RainbowDelimiter* —— 这些是 indent-guides.nix 与 rainbow-delimiters 引用的
# 自定义组名，必须在插件 setup 之前定义，否则启动早期报 "No highlight group"。
# 色值取 catppuccin mocha palette（青色系为主，与主题搭配）。
{ toLuaObject, ... }:
let
  # 仅这些组需要在插件加载前定义（indent-guides / rainbow-delimiters 引用）。
  earlyHighlights = {
    RainbowDelimiterRed = {
      fg = "#f38ba8"; # red
    };
    RainbowDelimiterYellow = {
      fg = "#f9e2af"; # yellow
    };
    RainbowDelimiterBlue = {
      fg = "#89b4fa"; # blue
    };
    RainbowDelimiterOrange = {
      fg = "#fab387"; # peach
    };
    RainbowDelimiterGreen = {
      fg = "#a6e3a1"; # green
    };
    RainbowDelimiterViolet = {
      fg = "#cba6f7"; # mauve
    };
    RainbowDelimiterCyan = {
      fg = "#89dceb"; # teal
    };

    # 七层彩虹缩进线（降一档明度，与 RainbowDelimiter* 解耦）。
    IndentGuide1 = {
      fg = "#c49198"; # 红 ← #f38ba8
    };
    IndentGuide2 = {
      fg = "#c3b887"; # 黄 ← #f9e2af
    };
    IndentGuide3 = {
      fg = "#7d9cc9"; # 蓝 ← #89b4fa
    };
    IndentGuide4 = {
      fg = "#d09e80"; # 橙 ← #fab387
    };
    IndentGuide5 = {
      fg = "#91bd8c"; # 绿 ← #a6e3a1
    };
    IndentGuide6 = {
      fg = "#a993cf"; # 紫 ← #cba6f7
    };
    IndentGuide7 = {
      fg = "#84b7c0"; # 青 ← #89dceb
    };

    # treesitter 语法作用域（ibl scope）：青色粗线。
    IndentScopeCyan = {
      fg = "#94e2d5"; # teal
      bold = true;
    };

    # 光标所在缩进作用域（mini-indentscope）：柔和青蓝。
    MiniIndentscopeSymbol = {
      fg = "#7aa2f7";
    };
    MiniIndentscopeSymbolOff = {
      fg = "#7aa2f7";
    };
  };

in
{
  theme = {
    enable = true;
    name = "catppuccin";
    style = "mocha";
    transparent = true;
  };

  # 早期定义（先于所有插件 setup）：indent-guides / rainbow-delimiters 引用的组。
  luaConfigRC.theme-early-highlights = ''
    do
      local early = ${toLuaObject earlyHighlights}
      for k, v in pairs(early) do vim.api.nvim_set_hl(0, k, v) end
    end
  '';
}
