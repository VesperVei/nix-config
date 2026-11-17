# 补全：blink-cmp（nvf 原生模块，替代 nvim-cmp + lspkind + luasnip）。
# 键位复刻原 nvim-cmp 设计：C-k/C-j 上下选、C-b/C-f 滚文档、C-Space 手动触发、
# C-e 中止、CR 确认、Tab/S-Tab 选择 + snippet 跳转 fallback。
# 高亮沿用 TokyoNight UI Design System（Pmenu* 组对 blink 依然生效）。
{
  toLuaObject,
  ...
}:
let
  # CMP 菜单/文档窗配色 —— 统一 UI Design System（TokyoNight Night palette）。
  # bg_dark #16161e（浮窗底）、bg #1a1b26（文档窗底，与菜单区分）、
  # blue #7aa2f7（主强调/选中/match）、magenta #bb9af7（蓝紫辅助/Snippet）、
  # fg #c0caf5（正文）、comment #565f89（来源标签等低对比信息）、fg_gutter #3b4261（边框）。
  # 归属：本表归 cmp.nix 所有，其他模块不得重复定义。
  cmpHighlights = {
    # Minimal Floating Completion：无边框、靠底色分层（bg_dark 菜单 / bg 文档）。
    Pmenu = {
      fg = "#c0caf5";
      bg = "#16161e";
    };
    # 选中条：柔和背景，不加粗，仅靠底色与名称色强调。
    PmenuSel = {
      fg = "#c0caf5";
      bg = "#292e42";
    };
    PmenuSbar = {
      bg = "#1a1b26";
    };
    PmenuThumb = {
      bg = "#3b4261";
    };
    CmpBorder = {
      fg = "#3b4261";
      bg = "#16161e";
    };
    # 文档窗：比菜单浅一档（bg），无边框，仅靠底色区分层级。
    CmpDoc = {
      fg = "#c0caf5";
      bg = "#1a1b26";
    };
    CmpDocBorder = {
      fg = "#3b4261";
      bg = "#1a1b26";
    };
    # blink-cmp 自身的高亮组（菜单结构与 nvim-cmp 的 Pmenu* 共存）。
    BlinkCmpMenu = {
      fg = "#c0caf5";
      bg = "NONE";
    };
    BlinkCmpMenuBorder = {
      fg = "#3b4261";
      bg = "#16161e";
    };
    BlinkCmpMenuSelection = {
      fg = "#c0caf5";
      bg = "#292e42";
    };
    BlinkCmpDoc = {
      fg = "#c0caf5";
      bg = "#1a1b26";
    };
    BlinkCmpDocBorder = {
      fg = "#3b4261";
      bg = "#1a1b26";
    };
    # 条目正文：match 用主强调 blue（不加粗，降低视觉噪音），fuzzy 弱一档。
    BlinkCmpLabel = {
      fg = "#c0caf5";
    };
    BlinkCmpLabelDeprecated = {
      fg = "#565f89";
      strikethrough = true;
    };
    BlinkCmpLabelMatch = {
      fg = "#7aa2f7";
    };
    BlinkCmpLabelDetail = {
      fg = "#565f89";
      italic = true;
    };
    BlinkCmpLabelDescription = {
      fg = "#565f89";
      italic = true;
    };
    # 来源标签：低对比度，不与名称竞争。
    BlinkCmpSource = {
      fg = "#565f89";
      italic = true;
    };
    # 类型标识（kind 文字部分）：统一降到 fg_dark，图标形状本身已可区分类型。
    BlinkCmpKind = {
      fg = "#a9b1d6";
    };
  };
in
{
  autocomplete.blink-cmp = {
    enable = true;
    setupOpts = {
      keymap = {
        preset = "none";
        "<C-space>" = [
          "show"
          "show_documentation"
          "hide_documentation"
        ];
        "<C-e>" = [
          "hide"
          "fallback"
        ];
        "<CR>" = [
          "select_and_accept"
          "fallback"
        ];

        "<C-k>" = [
          "select_prev"
          "fallback"
        ];
        "<C-j>" = [
          "select_next"
          "fallback"
        ];
        "<Tab>" = [
          "select_next"
          "fallback"
          "snippet_forward"
        ];
        "<S-Tab>" = [
          "select_prev"
          "fallback"
          "snippet_backward"
        ];

        "<C-b>" = [
          "scroll_documentation_up"
          "fallback"
        ];
        "<C-f>" = [
          "scroll_documentation_down"
          "fallback"
        ];
      };

      appearance = {
        nerd_font_variant = "mono";
        use_nvim_cmp_as_default = false;
      };

      completion = {
        keyword.range = "full";
        list.selection = {
          preselect = false;
          auto_insert = false;
        };
        documentation = {
          auto_show = true;
          auto_show_delay_ms = 150;
        };
        menu.draw.columns = [
          { kind = { }; }
          {
            label = {
              gap = 1;
              width.__raw = "{ fill = true; max = 50 }";
            };
            "label.description" = {
              width.__raw = ''{ fill = true; max = 30; ellipsis = "…" }'';
            };
          }
        ];
      };

      sources = {
        default = [
          "lsp"
          "path"
          "snippets"
          "buffer"
        ];
      };

      snippets.preset = "mini_snippets";
    };
  };

  # 补全高亮归本模块所有。早期应用 + ColorScheme 自动重放。
  luaConfigRC.cmp-highlights = ''
    do
      local hl = ${toLuaObject cmpHighlights}
      for k, v in pairs(hl) do vim.api.nvim_set_hl(0, k, v) end
    end
    local group = vim.api.nvim_create_augroup("chenhun_cmp", { clear = true })
    local function apply()
      local hl = ${toLuaObject cmpHighlights}
      for k, v in pairs(hl) do vim.api.nvim_set_hl(0, k, v) end
    end
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = group,
      desc = "Reapply cmp highlight groups after colorscheme change",
      callback = apply,
    })
  '';
}
