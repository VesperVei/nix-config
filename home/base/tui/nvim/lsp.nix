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

    formatOnSave = true;
    inlayHints.enable = true;

    trouble.enable = true;

    servers = {
      # nixd：flake 感知（nixpkgs expr 与格式化指向本仓库工具链）。
      nixd = {
        enable = true;
        cmd = [ (lib.getExe pkgs.nixd) ];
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
        settings.lua = {
          diagnostics.globals = [ "vim" ];
          workspace.checkThirdParty = false;
        };
      };

      ts_ls = {
        enable = true;
        root_markers = [
          "tsconfig.json"
          "jsconfig.json"
          "package.json"
          ".git"
        ];
      };

      bashls = {
        enable = true;
        root_markers = [ ".git" ];
      };

      clangd = {
        enable = true;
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
    };
  };

  languages = {
    enableFormat = true;
    enableTreesitter = true;
    enableExtraDiagnostics = true;

    nix.enable = true;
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

  comments.comment-nvim = {
    enable = true;
    setupOpts.pre_hook.__raw = "require('ts_context_commentstring.integrations.comment_nvim').create_pre_hook()";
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
  # python_venv.lua 由本仓库 lua/chenhun/ 提供（经 extraLuaScripts 追加到 rtp）。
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
