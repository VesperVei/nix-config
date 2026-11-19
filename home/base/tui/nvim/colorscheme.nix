# TokyoNight 主题：声明、风格、透明背景的唯一入口。
# 完整迁移自 feat/nixvim worktree 的 plugins/colorscheme.nix（UI Design System）。
#
# nvf 的 vim.theme.extraConfig 注入在官方 setup 调用之前 —— 因此这里完全接管 setup：
# 自己 require('tokyonight').setup（含 on_colors / on_highlights），nvf 随后生成的
# 官方 setup 调用是幂等的（同名参数覆盖），最终 colorscheme 生效时我们的覆盖已就位。
#
# 归属划分：cmp/blink 菜单高亮在 cmp.nix，bufferline 高亮在 ui.nix，其余全部在本文件。
{ lib, toLuaObject, ... }:
let
  # ── 统一 UI Design System 色板（TokyoNight Night palette）──────────────────
  # bg #1a1b26 / bg_dark #16161e / bg_highlight #292e42 / blue #7aa2f7（主强调）
  # magenta #bb9af7（蓝紫辅助）/ fg #c0caf5 / fg_dark #a9b1d6 / comment #565f89（muted）
  # fg_gutter #3b4261（边框）/ cyan #7dcfff / yellow #e0af68 / red #f7768e / green #9ece6a
  fg = "#c0caf5";
  bgVisual = "#292e42";
  floatBg = "#16161e"; # bg_dark：主浮窗（补全菜单/picker 列表）
  floatBgSoft = "#1a1b26"; # bg：二级浮窗（文档/Hover）
  floatBorder = "#3b4261"; # fg_gutter：浮窗边框
  floatTitle = "#7aa2f7"; # blue：浮窗标题
  floatFg = "#c0caf5"; # fg：浮窗正文
  floatFgMuted = "#565f89"; # comment：次要信息/来源标签
  floatSelect = "#292e42"; # bg_highlight：选中项（柔和，不刺眼）
  accent = "#7aa2f7"; # 主强调
  accentAlt = "#bb9af7"; # 蓝紫辅助
  warm = "#e0af68"; # yellow：警告/修改标记

  # 定义但不依赖主题的组：早期（先于插件 setup）写入。
  # 彩虹括号采用 tokyonight 色板；IndentGuide* 为 Dual Active Indent System 的静态七层缩进线
  # （彩虹七色降一档明度，与 RainbowDelimiter* 解耦）。
  earlyHighlights = {
    RainbowDelimiterRed = {
      fg = "#f7768e";
    };
    RainbowDelimiterYellow = {
      fg = "#e0af68";
    };
    RainbowDelimiterBlue = {
      fg = "#7aa2f7";
    };
    RainbowDelimiterOrange = {
      fg = "#ff9e64";
    };
    RainbowDelimiterGreen = {
      fg = "#9ece6a";
    };
    RainbowDelimiterViolet = {
      fg = "#bb9af7";
    };
    RainbowDelimiterCyan = {
      fg = "#7dcfff";
    };

    IndentGuide1 = {
      fg = "#c98a92";
    }; # 红  ← RainbowDelimiterRed   #f7768e
    IndentGuide2 = {
      fg = "#c2a878";
    }; # 黄  ← RainbowDelimiterYellow #e0af68
    IndentGuide3 = {
      fg = "#7f9ccc";
    }; # 蓝  ← RainbowDelimiterBlue   #7aa2f7
    IndentGuide4 = {
      fg = "#cf9270";
    }; # 橙  ← RainbowDelimiterOrange #ff9e64
    IndentGuide5 = {
      fg = "#8fbb84";
    }; # 绿  ← RainbowDelimiterGreen  #9ece6a
    IndentGuide6 = {
      fg = "#a48fc4";
    }; # 紫  ← RainbowDelimiterViolet #bb9af7
    IndentGuide7 = {
      fg = "#8ab5be";
    }; # 青  ← RainbowDelimiterCyan   #7dcfff

    # Treesitter 语法作用域（ibl scope）：青蓝粗线，两层作用域中的强强调。
    IndentScopeCyan = {
      fg = "#7dcfff";
      bold = true;
    };

    # 光标所在缩进作用域（mini-indentscope）：更深的海蓝、非粗体，弱于 ibl scope。
    MiniIndentscopeSymbol = {
      fg = "#4a72c4";
    };
    MiniIndentscopeSymbolOff = {
      fg = "#4a72c4";
    };
  };

  # 覆盖 tokyonight / 插件自带高亮：经 on_highlights 注入主题，
  # 并由 ColorScheme autocmd 在每次 colorscheme 后重新应用。
  themedHighlights = {
    Normal = {
      bg = "NONE";
    };
    NormalNC = {
      bg = "NONE";
    };
    MsgArea = {
      bg = "NONE";
    };
    SignColumn = {
      bg = "NONE";
    };
    WinSeparator = {
      fg = floatBorder;
    };

    # snacks explorer / picker 替代了 NvimTree/Telescope，保持透明 + 同一浮窗语言。
    SnacksNormal = {
      fg = floatFg;
      bg = "NONE";
    };
    SnacksBorder = {
      fg = floatBorder;
      bg = "NONE";
    };
    SnacksPickerBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    SnacksPickerPreviewBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    SnacksPickerInputBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    SnacksPickerListBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    SnacksPickerNormal = {
      fg = floatFg;
      bg = "NONE";
    };
    SnacksPickerPreview = {
      fg = floatFg;
      bg = "NONE";
    };
    SnacksPickerInput = {
      fg = floatFg;
      bg = "NONE";
    };
    SnacksPickerMatch = {
      fg = accent;
      bold = true;
    };
    SnacksPickerSelected = {
      fg = floatFg;
      bg = floatSelect;
    };
    SnacksExplorerNormal = {
      fg = floatFg;
      bg = "NONE";
    };
    SnacksDashboardHeader = {
      fg = accent;
    };
    SnacksDashboardDesc = {
      fg = floatFg;
    };
    SnacksDashboardKey = {
      fg = accentAlt;
    };

    # Dropbar 位于 winbar，保持透明，避免打开文件时继承深色底。
    WinBar = {
      fg = floatFg;
      bg = "NONE";
    };
    WinBarNC = {
      fg = "#a9b1d6";
      bg = "NONE";
    };
    DropBarKindFile = {
      fg = floatFg;
      bg = "NONE";
    };
    DropBarKindDir = {
      fg = accentAlt;
      bg = "NONE";
    };
    DropBarIconKindFile = {
      bg = "NONE";
    };
    DropBarIconKindFolder = {
      fg = accentAlt;
      bg = "NONE";
    };
    DropBarIconUISeparator = {
      fg = floatFgMuted;
      bg = "NONE";
    };

    # 通用浮窗卡片：深海蓝底、柔和边框、冷白正文、muted 次要信息。
    NormalFloat = {
      fg = floatFg;
      bg = floatBg;
    };
    FloatBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    FloatTitle = {
      fg = floatTitle;
      bg = floatBg;
      bold = true;
    };
    DiagnosticFloatingError = {
      fg = "#f7768e";
      bg = floatBgSoft;
    };
    DiagnosticFloatingWarn = {
      fg = warm;
      bg = floatBgSoft;
    };
    DiagnosticFloatingInfo = {
      fg = accent;
      bg = floatBgSoft;
    };
    DiagnosticFloatingHint = {
      fg = "#9ece6a";
      bg = floatBgSoft;
    };

    # 视觉选区与 CursorLine。
    Visual = {
      bg = bgVisual;
    };
    CursorLine = {
      bg = "NONE";
    };
    CursorLineNr = {
      fg = accent;
      bold = true;
    };
    LineNr = {
      fg = "#3b4261";
    };
    Directory = {
      fg = accent;
    };

    # Noice / Hover / Signature 统一为同一套浮窗语言。
    NoicePopup = {
      fg = floatFg;
      bg = floatBgSoft;
    };
    NoicePopupBorder = {
      fg = floatBorder;
      bg = floatBgSoft;
    };
    NoicePopupTitle = {
      fg = floatTitle;
      bg = floatBgSoft;
      bold = true;
    };
    NoicePopupmenu = {
      fg = floatFg;
      bg = floatBg;
    };
    NoicePopupmenuSelected = {
      fg = floatFg;
      bg = floatSelect;
    };
    NoiceCmdlinePopup = {
      fg = floatFg;
      bg = floatBgSoft;
    };
    NoiceCmdlinePopupBorder = {
      fg = floatBorder;
      bg = floatBgSoft;
    };
    NoiceCmdlinePopupTitle = {
      fg = floatTitle;
      bg = floatBgSoft;
      bold = true;
    };
    LspSignatureActiveParameter = {
      fg = warm;
      bold = true;
    };

    # Trouble：侧栏浮窗遵循同一语言。
    TroubleNormal = {
      fg = floatFg;
      bg = floatBg;
    };
    TroubleBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    TroubleText = {
      fg = floatFg;
    };
    TroubleTextInformation = {
      fg = accent;
    };
    TroubleTextWarning = {
      fg = warm;
    };
    TroubleTextError = {
      fg = "#f7768e";
    };
    TroubleFile = {
      fg = accentAlt;
    };

    # WhichKey：弹出菜单与补全菜单同语言。
    WhichKey = {
      fg = accent;
    };
    WhichKeyGroup = {
      fg = accentAlt;
    };
    WhichKeyDesc = {
      fg = floatFg;
    };
    # which-key 用 WhichKeySeparator（旧版误拼 Seperator，已去掉避免残留组）。
    WhichKeySeparator = {
      fg = floatFgMuted;
    };
    WhichKeyFloat = {
      fg = floatFg;
      bg = floatBg;
    };
    WhichKeyBorder = {
      fg = floatBorder;
      bg = floatBg;
    };
    WhichKeyValue = {
      fg = floatFgMuted;
    };

    # tiny-inline-diagnostic：透明编辑器下不放实心底块。
    TinyInlineBackground = {
      fg = floatFg;
      bg = "NONE";
    };
    TinyInlineArrow = {
      fg = accentAlt;
      bg = "NONE";
    };

    # LSP Inlay Hints：蓝直体，与 Comment（灰斜体）一眼可辨。
    LspInlayHint = {
      fg = "#737aa2";
      bg = "NONE";
    };
  };
in
{
  theme = {
    enable = true;
    name = "tokyonight";
    style = "night";
    transparent = true;

    # 完全接管 setup：on_colors / on_highlights 注入 UI Design System 覆盖。
    # nvf 随后生成的官方 setup 以相同参数再次调用（幂等），colorscheme 仍由 nvf 触发。
    extraConfig = ''
      -- 供各插件模块复用的高亮恢复函数
      _G.ChenhunApplyHighlights = function()
        local early = ${toLuaObject earlyHighlights}
        local themed = ${toLuaObject themedHighlights}
        for k, v in pairs(early) do vim.api.nvim_set_hl(0, k, v) end
        for k, v in pairs(themed) do vim.api.nvim_set_hl(0, k, v) end
      end

      -- 早期定义（先于所有插件 setup）：不依赖主题的组，
      -- 否则 ibl / rainbow-delimiters 启动早期引用会报 "No highlight group" 硬错误。
      do
        local early = ${toLuaObject earlyHighlights}
        for k, v in pairs(early) do vim.api.nvim_set_hl(0, k, v) end
      end

      require("tokyonight").setup({
        style = "night",
        transparent = true,
        styles = { sidebars = "transparent", floats = "transparent" },
        on_colors = function(colors)
          colors.border = "${floatBorder}"
          colors.fg = "${fg}"
          colors.bg_visual = "${bgVisual}"
        end,
        on_highlights = function(hl, c)
          for k, v in pairs(${toLuaObject themedHighlights}) do
            hl[k] = v
          end
        end,
      })

      -- 主题切换后重放（:colorscheme 的顺序是 ColorSchemePre → hi clear → ColorScheme，
      -- 自定义组会被清空，ibl 在 ColorScheme 回调里会重新索引 IndentScopeCyan 等组）。
      local group = vim.api.nvim_create_augroup("chenhun_colorscheme", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        desc = "Reapply chenhun highlight groups after colorscheme change",
        callback = function() _G.ChenhunApplyHighlights() end,
      })
    '';
  };
}
