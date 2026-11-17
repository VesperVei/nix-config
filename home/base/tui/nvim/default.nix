# Neovim 配置入口 —— nvf 模块化构建（仿 erinite/nixos 仓库的「一功能一文件 + mkMerge」模式）。
#
# 架构：
# - nvf（github:notashelf/nvf）负责生成 Neovim 全部配置，替代旧 lazy.nvim / nixvim。
# - 每个功能一个子文件，返回 programs.nvf.settings.vim 的一个片段，由 mkMerge 合并。
# - mkKeymap / mkKeymapd / mkKeymaps 为键位工厂（带中文 desc，供 which-key 显示），
#   经 arg 闭包下发给各子文件。
# - 键位与配色沿用 feat/nixvim worktree 的设计（keymaps-cn.lua / TokyoNight UI Design System）。
# - 旧 feat/nixvim worktree 冻结为参考：时序坑文档见其 AGENTS.md。
# - 参考仓库：~/.myutils/nixos（erinite，nvf 模式出处）。
{
  nvf,
  pkgs,
  lib,
  ...
}:
let
  # nvf 扩展 lib：toLuaObject 等（原 nixvim 的 lib.nixvim.toLuaObject 等价物）。
  nvflib = nvf.lib;
  toLuaObject = nvflib.nvim.lua.toLuaObject;

  # ===== 键位工厂（经闭包下发到各子文件）=====
  # mkKeymap：完整版（可覆盖 silent/noremap）；mkKeymapd：带 desc 的默认版；
  # mkKeymaps：无 desc 版；mkKeymapr：remap 版（<Plug>(...) 映射需要）。
  mkKeymap =
    mode: key: action: desc:
    {
      silent ? true,
      noremap ? true,
    }:
    {
      inherit
        mode
        key
        action
        silent
        noremap
        desc
        ;
    };
  mkKeymapd =
    mode: key: action: desc:
    mkKeymap mode key action desc { };
  mkKeymaps =
    mode: key: action:
    mkKeymap mode key action "" { };
  # remap 版（<Plug>(...) 映射需要 noremap = false）
  mkKeymapr = mode: key: action: desc: {
    mode = mode;
    key = key;
    action = action;
    desc = desc;
    silent = true;
    noremap = false;
  };

  arg = {
    inherit
      mkKeymap
      mkKeymapd
      mkKeymaps
      mkKeymapr
      lib
      pkgs
      toLuaObject
      ;
  };
in
{
  imports = [ nvf.homeModules.nvf ];

  programs.nvf = {
    enable = true;
  };

  home.shellAliases = {
    vim = "nvim";
  };

  home.packages = with pkgs; [
    git
    lazygit
    ripgrep
    fd
  ];

  programs.nvf.settings.vim = lib.mkMerge [
    { package = pkgs.neovim-unwrapped; }
    (import ./settings.nix)
    (import ./keymaps.nix arg)
    (import ./colorscheme.nix { inherit lib toLuaObject; })
    (import ./ui.nix { inherit (arg) mkKeymapd lib toLuaObject; })
    (import ./cmp.nix { inherit toLuaObject; })
    (import ./explorer.nix { inherit (arg) mkKeymapd; })
    (import ./indent-guides.nix)
    (import ./terminal.nix { inherit (arg) mkKeymapd; })
    (import ./git.nix { inherit (arg) mkKeymapd mkKeymapr; })
    (import ./lsp.nix { inherit lib pkgs; })
    (import ./misc.nix { inherit pkgs; })
  ];
}
