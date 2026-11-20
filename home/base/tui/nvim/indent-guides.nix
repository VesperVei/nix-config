# Dual Active Indent System —— 迁移自 feat/nixvim worktree 的 plugins/indent-guides.nix。
#
# 两层缩进指示，职责分离：
#   - indent-blankline（ibl）
#       · 静态七层彩虹缩进线，使用独立的低饱和 IndentGuide1..7 高亮组，
#         与 rainbow-delimiters 的 RainbowDelimiter* 解耦（只借鉴色相顺序）。
#       · Treesitter 语法作用域（当前代码块边界），使用 IndentScopeCyan 粗线。
#   - mini-indentscope
#       · 光标所在行的缩进作用域（当前激活块），柔和蓝色。
#       · 位置与 ibl 的 scope 正交：ibl 在 scope 边界缩进列（外一层）画粗线 ┃，
#         mini 在光标缩进列（内一层）画 │，两者列不同，不会叠字。
#
# 高亮组定义全部集中在 colorscheme.nix（earlyHighlights）。
{
  lib,
  ...
}:
let
  # 嵌套在 attrset 深处的 Lua 值：__raw 不会被 nvf 解析，必须用 mkLuaInline。
  luaInline = lib.generators.mkLuaInline;
in
{
  visuals.indent-blankline = {
    enable = true;
    setupOpts = {
      indent = {
        char = "│";
        tab_char = "│";
        highlight = [
          "IndentGuide1"
          "IndentGuide2"
          "IndentGuide3"
          "IndentGuide4"
          "IndentGuide5"
          "IndentGuide6"
          "IndentGuide7"
        ];
      };
      scope = {
        enabled = true;
        char = "┃";
        show_start = false;
        show_end = false;
        show_exact_scope = true;
        highlight = [ "IndentScopeCyan" ];
      };
      exclude = {
        filetypes = [
          ""
          "snacks_dashboard"
          "checkhealth"
          "help"
          "lspinfo"
          "man"
          "markdown"
          "norg"
          "snacks_picker_input"
          "snacks_picker_list"
          "terminal"
        ];
        buftypes = [
          "nofile"
          "prompt"
          "quickfix"
          "terminal"
        ];
      };
    };
  };

  # mini-indentscope（nvf 原生模块）。
  mini.indentscope = {
    enable = true;
    setupOpts = {
      symbol = "│";
      draw = {
        priority = 2;
        delay = 40;
        animation = luaInline "require('mini.indentscope').gen_animation.none()";
        predicate = luaInline "function(scope) return not scope.body.is_incomplete end";
      };
      options = {
        # none：不依赖上下边界行，scope 就是"光标所在缩进层级的连续行段"。
        border = "none";
        # indent_at_cursor = false：作用域只按光标所在行的缩进算，不掺光标列。
        # 否则光标停在行尾（列很大）会退化成单行 scope。
        indent_at_cursor = false;
        try_as_border = true;
        n_lines = 500;
      };
      mappings = {
        object_scope = "ii";
        object_scope_with_border = "ai";
        goto_top = "[i";
        goto_bottom = "]i";
      };
    };
  };

  # mini 启动时用 { default = true } 定义 MiniIndentscopeSymbol，且每次 ColorScheme
  # 都重新按 default 链接到 Delimiter；需在 mini 自己的 ColorScheme 回调之后重设该组，
  # 否则主题切换后丢色。（mini 会接管 ii/ai/[i/]i。）
  # 色值与 colorscheme.nix 的 earlyHighlights.MiniIndentscopeSymbol 保持一致。
  luaConfigRC.indent-guides-highlights = ''
    local group = vim.api.nvim_create_augroup("chenhun_indent_guides", { clear = true })
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = group,
      desc = "Reapply mini.indentscope symbol palette after colorscheme change",
      callback = function()
        vim.api.nvim_set_hl(0, "MiniIndentscopeSymbol", { fg = "#7aa2f7" })
        vim.api.nvim_set_hl(0, "MiniIndentscopeSymbolOff", { fg = "#7aa2f7" })
      end,
    })
  '';
}
