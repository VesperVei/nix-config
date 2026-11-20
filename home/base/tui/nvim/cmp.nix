# 补全：blink-cmp（nvf 原生模块，替代 nvim-cmp + lspkind + luasnip）。
# 键位复刻原 nvim-cmp 设计：C-k/C-j 上下选、C-b/C-f 滚文档、C-Space 手动触发、
# C-e 中止、CR 确认、Tab/S-Tab 选择 + snippet 跳转 fallback。
# 高亮走 catppuccin 默认集成，无定制。
{
  lib,
  ...
}:
let
  luaInline = lib.generators.mkLuaInline;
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
        # blink 1.10：draw.components 是「完整组件定义」的覆盖层（不是增量 patch），
        # 校验对 text/highlight 做 function 类型检查，故自定义组件必须自己给出 text（及 highlight）。
        # 这里只按需重定义 label / label_description，label 带 fuzzy match 与 detail 着色。
        menu.draw = {
          # columns 是「字符串数组的数组」：每个 column 是组件名列表。
          columns = [
            [ "kind" ]
            [
              "label"
              "label_description"
            ]
          ];
          components = {
            label = {
              width = luaInline "{ fill = true; max = 50 }";
              text = luaInline "function(ctx) return ctx.label .. (ctx.label_detail or '') end";
              highlight = luaInline ''
                function(ctx)
                  local label = ctx.label
                  local hl = {
                    { 0, #label, group = ctx.deprecated and 'BlinkCmpLabelDeprecated' or 'BlinkCmpLabel' },
                  }
                  if ctx.label_detail then
                    table.insert(hl, { #label, #label + #ctx.label_detail, group = 'BlinkCmpLabelDetail' })
                  end
                  for _, idx in ipairs(ctx.label_matched_indices or {}) do
                    table.insert(hl, { idx, idx + 1, group = 'BlinkCmpLabelMatch' })
                  end
                  return hl
                end
              '';
            };
            label_description = {
              width = luaInline ''{ max = 30; ellipsis = true }'';
              text = luaInline "function(ctx) return ctx.label_description end";
              highlight = "BlinkCmpLabelDescription";
            };
          };
        };
      };

      sources = {
        default = [
          "lsp"
          "path"
          "snippets"
          "buffer"
        ];
      };

      # snippet 引擎用 nvim 原生 vim.snippet（0.12 内置）。
      # 先前误设 mini_snippets 但从未安装 mini.snippets 插件，
      # blink 的 active() 每次 InsertCharPre 都会 error 刷屏。
      snippets.preset = "default";
    };
  };
}
