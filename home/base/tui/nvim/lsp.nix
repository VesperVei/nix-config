# LSP / 语法 / 格式化 / 诊断：nvf 的 lsp + languages + treesitter + formatter + diagnostics 模块。
# 服务器经 vim.lsp.servers.<name>（nvf 0.3+ schema：enable/cmd/root_markers/settings）声明，
# vim.lsp.presets.<name>.enable 是等价便捷开关。
# basedpyright：pyright 社区 fork，额外支持 inlayHints（原 pyright 不支持）。
# 动态部分（python venv 感知）保留 lua（chenhun.python_venv），经 luaConfigRC 桥接。
{
  lib,
  pkgs,
  ...
}:
{
  lsp = {
    enable = true;

    # ===== 屏蔽 nvf LSP/trouble 模块的 <leader>l* 默认键位 =====
    # 这些默认键（lgd/lgD/lgt/lgi/lgr/lgn/lgp/lh/ls/ln/la/lf/le/lH/lS/lw*
    # 及 trouble 的 lwd/ld/lr）带 desc 被 which-key 收录，使 <leader>lg 成为
    # 歧义前缀——按 <leader>lg（LazyGit）会弹 which-key 等待后续键而非直达。
    # mkMappingOption 是 nullOr str，设 null 即不注册该键。
    # 功能无损：等价键在 keymaps.nix（gd/gD/gi/gt/gR/[d/]d/K/<leader>ca/
    # <leader>rn/<leader>mp/<leader>D/<leader>d），document symbols 走 <leader>x 组。
    mappings = {
      goToDefinition = null;
      goToDeclaration = null;
      goToType = null;
      listImplementations = null;
      listReferences = null;
      nextDiagnostic = null;
      previousDiagnostic = null;
      openDiagnosticFloat = null;
      documentHighlight = null;
      listDocumentSymbols = null;
      addWorkspaceFolder = null;
      removeWorkspaceFolder = null;
      listWorkspaceFolders = null;
      listWorkspaceSymbols = null;
      hover = null;
      signatureHelp = null;
      renameSymbol = null;
      codeAction = null;
      format = null;
      toggleFormatOnSave = null;
    };
    trouble.mappings = {
      workspaceDiagnostics = null;
      documentDiagnostics = null;
      lspReferences = null;
    };

    formatOnSave = true;
    inlayHints.enable = true;

    trouble.enable = true;

    servers = {
      # nixd：flake 感知（nixpkgs expr 与格式化指向本仓库工具链）。
      nixd = {
        enable = true;
        cmd = [ (lib.getExe pkgs.nixd) ];
        filetypes = [ "nix" ];
        root_markers = [
          "flake.nix"
          ".git"
        ];
        settings.nixd = {
          nixpkgs.expr = ''
            import (builtins.getFlake (builtins.toString ./.)).inputs.nixpkgs {
              system = "aarch64-darwin";
              config.allowUnfree = true;
            }
          '';
          formatting.command = [ (lib.getExe pkgs.alejandra) ];
        };
      };

      basedpyright = {
        enable = true;
        filetypes = [ "python" ];
        settings.basedpyright = {
          analysis = {
            autoSearchPaths = true;
            typeCheckingMode = "basic";
            useLibraryCodeForTypes = true;
            diagnosticMode = "openFilesOnly";
          };
        };
      };

      lua_ls = {
        enable = true;
        filetypes = [ "lua" ];
        settings.lua = {
          diagnostics.globals = [ "vim" ];
          workspace.checkThirdParty = false;
        };
      };

      # TS/JS 由 languages.typescript 的 lsp.servers 声明（typescript-language-server preset，
      # 已含 cmd/filetypes/handlers）。此处不再重复声明 ts_ls，避免同一 server 双份 vim.lsp.config。

      bashls = {
        enable = true;
        filetypes = [
          "bash"
          "sh"
          "ash"
          "dash"
        ];
        root_markers = [ ".git" ];
      };

      clangd = {
        enable = true;
        filetypes = [
          "c"
          "cpp"
          "objc"
          "objcpp"
          "cuda"
        ];
        root_markers = [
          "compile_commands.json"
          ".clangd"
          ".git"
        ];
      };

      emmet_ls = {
        enable = true;
        filetypes = [
          "html"
          "css"
          "javascriptreact"
          "typescriptreact"
        ];
      };

      marksman = {
        enable = true;
        filetypes = [
          "markdown"
          "markdown.mdx"
        ];
      };

      # —— 以下为补齐 home/base/tui/editors/packages.nix 中已安装的 LSP ——
      terraformls = {
        enable = true;
        filetypes = [
          "terraform"
          "terraform-vars"
        ];
      };

      jsonnet_ls = {
        enable = true;
        filetypes = [ "jsonnet" ];
      };

      dockerls = {
        enable = true;
        filetypes = [ "dockerfile" ];
      };

      cmake = {
        enable = true;
        filetypes = [ "cmake" ];
      };

      zls = {
        enable = true;
        filetypes = [ "zig" ];
      };

      tailwindcss = {
        enable = true;
        filetypes = [
          "html"
          "css"
          "javascript"
          "javascriptreact"
          "typescript"
          "typescriptreact"
        ];
      };

      eslint = {
        enable = true;
        filetypes = [
          "javascript"
          "javascriptreact"
          "typescript"
          "typescriptreact"
          "vue"
        ];
      };
    };
  };

  # 说明：nvf 的 lsp.servers 只做「启用 + 覆盖」，nvim 0.12 运行时已不含内置 lspconfig
  # 定义；若某 server 缺 filetypes，vim.lsp.enable 原生语义会把它 attach 到任何能解析
  # root_dir 的缓冲区（含 toggleterm 终端缓冲区），nixd 的 inlay 请求会因非 file:// URI
  # 报 -32602 刷屏（nixd 是 clangd fork，报错文案里写的是 clangd）。
  # 因此上方 servers 全部显式声明 filetypes —— 这是本配置的唯一事实来源。


  languages = {
    enableFormat = true;
    enableTreesitter = true;
    enableExtraDiagnostics = true;

    # nix：LSP 关闭语言模块的 preset/genAttrs（默认 nil，且会与下方手动
    # vim.lsp.servers.nixd 三重定义 cmd/root_markers 报 multiple times），
    # nixd 完全由 vim.lsp.servers.nixd 手动声明（flake 感知配置）。
    nix.lsp.enable = false;
    markdown.enable = true;
    toml.enable = true;
    yaml.enable = true;
    json.enable = true;
    html.enable = true;
    css.enable = true;
    clang.enable = true;
    bash.enable = true;
    python = {
      enable = true;
      format.type = [
        "isort"
        "black"
      ];
      lsp.servers = [ "basedpyright" ];
    };
    typescript = {
      enable = true;
      lsp.servers = [ "typescript-language-server" ];
    };
  };

  treesitter = {
    enable = true;
    fold = true;
  };

  # treesitter.fold 只设 foldmethod=expr + foldexpr，不设 foldlevel。
  # foldlevel 是 window-local，且 Neovim 默认 0 = 全部收起（打开新文件整文件折叠）。
  # 故在 FileType 时设 foldlevel=2：默认展开两层，更深的嵌套块收起。
  # 进 nvf_treesitter augroup（与 nvf 自己的 fold autocmd 同组，执行顺序无冲突：
  # 两者都是 FileType 回调，本回调只补 foldlevel，不覆盖 foldmethod/foldexpr）。
  luaConfigRC.treesitter-foldlevel = ''
    vim.api.nvim_create_autocmd("FileType", {
      group = "nvf_treesitter",
      pattern = "*",
      callback = function()
        vim.wo[0][0].foldlevel = 2
      end,
    })
  '';

  # 语法感知的 textobject 选择与跳转（按键在 keymaps.nix 声明）。
  treesitter.context.enable = true;
  treesitter.textobjects = {
    enable = true;
    setupOpts = {
      select.lookahead = true;
      move.set_jumps = true;
    };
  };

  autopairs.nvim-autopairs = {
    enable = true;
    setupOpts = {
      check_ts = true;
      ts_config = {
        lua = [ "string" ];
        javascript = [ "template_string" ];
        java = false;
      };
    };
  };

  # ts-context-commentstring：按 treesitter 节点确定注释风格（JSX/模板字符串等），
  # nvf 无对应模块，经 extraPlugins 安装（comment-nvim 的 pre_hook 依赖它）。
  extraPlugins = {
    nvim-ts-context-commentstring = {
      package = pkgs.vimPlugins.nvim-ts-context-commentstring;
    };
  };

  comments.comment-nvim = {
    enable = true;
    setupOpts.pre_hook = lib.generators.mkLuaInline
      "require('ts_context_commentstring.integrations.comment_nvim').create_pre_hook()";
  };

  # 格式化（conform-nvim）：保存时自动格式化，LSP fallback。
  formatter.conform-nvim = {
    enable = true;
    setupOpts = {
      formatters_by_ft = {
        javascript = [ "prettier" ];
        typescript = [ "prettier" ];
        javascriptreact = [ "prettier" ];
        typescriptreact = [ "prettier" ];
        css = [ "prettier" ];
        html = [ "prettier" ];
        json = [ "prettier" ];
        yaml = [ "prettier" ];
        markdown = [ "prettier" ];
        liquid = [ "prettier" ];
        nix = [ "alejandra" ];
        lua = [ "stylua" ];
        python = [
          "isort"
          "black"
        ];
      };
      format_on_save = {
        lsp_fallback = true;
        timeout_ms = 1000;
      };
    };
  };

  # 异步 linter（eslint_d 等）。
  diagnostics.nvim-lint = {
    enable = true;
    linters_by_ft = {
      javascript = [ "eslint_d" ];
      typescript = [ "eslint_d" ];
      javascriptreact = [ "eslint_d" ];
      typescriptreact = [ "eslint_d" ];
      python = [ ];
    };
  };

  # 诊断展示：signs 配置 + 行内诊断交给 tiny-inline-diagnostic（misc.nix）。
  luaConfigRC.lsp-diagnostics = ''
    local signs = { Error = " ", Warn = " ", Hint = "󰠠 ", Info = " " }
    for type, icon in pairs(signs) do
      local hl = "DiagnosticSign" .. type
      vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
    end

    vim.diagnostic.config({
      virtual_text = false,
      signs = true,
      underline = true,
      update_in_insert = false,
      severity_sort = true,
      float = { border = "rounded", source = "if_many", focusable = false, header = "", prefix = "" },
    })
  '';

  # 动态 LSP 桥接：python venv 感知的 pyright 设置（原 chenhun.nixvim_lsp）。
  # python_venv.lua 由 xdg.configFile 落到 $XDG_CONFIG_HOME/nvim/lua/chenhun/ 后 require 可用。
  luaConfigRC.python-venv-bridge = ''
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
      callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == "basedpyright" then
          local ok, python_venv = pcall(require, "chenhun.python_venv")
          if ok and python_venv.on_pyright_attach then
            python_venv.on_pyright_attach(ev.buf)
          end
        end
      end,
    })
  '';
}
