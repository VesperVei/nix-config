# 其余插件与 Lua 资产桥接：
# - substitute / auto-session / vim-suda / tiny-inline-diagnostic / nvim-tmux-navigator：
#   nvf 无对应模块 → extraPlugins + 手动 setup。
# - nvim-surround 用 nvf 原生 utility.surround（mini.surround 替代 nvim-surround）。
# - chenhun.python_venv.lua：本仓库 lua/chenhun/ 提供，经 default.nix 的
#   xdg.configFile 落到 $XDG_CONFIG_HOME/nvim/lua/ 后由 require 加载。
{
  pkgs,
  ...
}:
{
  # 语法感知的包围符编辑（mini.surround，替代原 nvim-surround）。
  utility.surround.enable = true;

  # 彩虹括号（高亮组在 colorscheme.nix）。
  visuals.rainbow-delimiters.enable = true;

  extraPackages = [
    pkgs.age
    pkgs.nix
  ];

  extraPlugins = {
    # tiny-inline-diagnostic：行内诊断（modern preset + 透明背景，取代 virtual_text）。
    tiny-inline-diagnostic = {
      package = pkgs.vimPlugins.tiny-inline-diagnostic-nvim;
      setup = ''
        require('tiny-inline-diagnostic').setup({
          preset = "modern",
          transparent_bg = true,
          transparent_cursorline = true,
          hi = {
            error = "DiagnosticError",
            warn = "DiagnosticWarn",
            info = "DiagnosticInfo",
            hint = "DiagnosticHint",
            arrow = "TinyInlineArrow",
            background = "TinyInlineBackground",
            mixing_color = "Normal",
          },
          options = {
            show_source = { enabled = false, if_many = false },
            use_icons_from_diagnostic = true,
            set_arrow_to_diag_color = false,
            throttle = 20,
            softwrap = 30,
            add_messages = {
              messages = true,
              display_count = false,
              use_max_severity = false,
              show_multiple_glyphs = true,
            },
            multilines = {
              enabled = false,
              always_show = false,
              trim_whitespaces = true,
              tabstop = 2,
            },
            show_all_diags_on_cursorline = false,
            show_diags_only_under_cursor = false,
            show_related = { enabled = true, max_count = 2 },
            enable_on_insert = false,
            enable_on_select = false,
            override_open_float = true,
            overflow = { mode = "wrap", padding = 0 },
            break_line = { enabled = false, after = 32 },
            virt_texts = { priority = 2048 },
          },
        })
      '';
    };

    # substitute：寄存器替换（s/ss/S 键位在 keymaps.nix）。
    substitute = {
      package = pkgs.vimPlugins.substitute-nvim;
      setup = "require('substitute').setup()";
    };

    # auto-session：目录级会话管理（w 前缀键位在 keymaps.nix）。
    auto-session = {
      package = pkgs.vimPlugins.auto-session;
      # 纯手动会话管理：启动/退出不做任何自动恢复与保存（避免跨 worktree
      # 会话串扰与已删除文件的残留 buffer），只用 <leader>w 前缀手动操作。
      setup = ''
        require('auto-session').setup({
          auto_session_create_enabled = false,
          auto_save_enabled = false,
          auto_restore_enabled = false,
          auto_session_suppress_dirs = { "~/", "~/Downloads", "/" },
        })
      '';
    };

    # vim-suda：sudo 读写（<leader>sw / <leader>sr）。
    vim-suda = {
      package = pkgs.vimPlugins.vim-suda;
    };

    # nvim-tmux-navigator：nvim 与 tmux 窗口无缝跳转（插件默认 <C-hjkl> 键位）。
    nvim-tmux-navigator = {
      package = pkgs.vimPlugins.vim-tmux-navigator;
    };
  };

  # 自定义 Lua 模块（chenhun.*）：不在此处声明（nvf 的 extraLuaFiles 仅逐文件 dofile，
  # 不进 rtp、无法 require），改由 default.nix 的 xdg.configFile 落到
  # $XDG_CONFIG_HOME/nvim/lua/。该目录不在 nvf wrapper 的 rtp 内，故此处统一追加 rtp
  # 并预加载（rtp append 只做一次，模块自身的 autocmd 副作用随之生效）。
  # - python_venv：LspAttach 桥接 basedpyright venv 设置。
  # - project_root：项目根检测（git → lsp → markers → cwd），供 snacks picker 等调用。
  luaConfigRC.lua-modules-preload = ''
    vim.opt.runtimepath:append(vim.fn.expand("~/.config/nvim"))
    pcall(require, "chenhun.python_venv")
    pcall(require, "chenhun.project_root")
    pcall(function()
      require("chenhun.age").setup()
    end)
  '';
}
