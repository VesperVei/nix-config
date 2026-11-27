{
  description = "Whiteboard user Home Manager config";
  nixConfig = {
    extra-substituters = [
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-darwin = {
    #   url = "github:lnl7/nix-darwin";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents.url = "github:numtide/llm-agents.nix";

    # Ponytail is loaded from its source tree so Nix can apply the minimal
    # OpenCode V2 agent-scope patch while retaining upstream commands/skills.
    ponytail = {
      url = "git+https://github.com/DietrichGebert/ponytail.git?ref=refs/tags/v5.3.3&shallow=1";
      flake = false;
    };

    # Neovim 分布式框架：声明式模块替代手写 lazy.nvim 配置
    nvf = {
      # 锁定的是 main 分支修订 d38e36c（v26.07 release 之后约 4 个月），
      # 其自带包（prettier-plugin-pug 等）需要 nixpkgs unstable 才有的
      # pnpm_12（26.05 稳定版只有 pnpm_8..11，follows 会 callPackage 报
      # "required argument pnpm_12" 而终止求值）。
      # 注意：v26.07 release tag 本身与 26.05 配套（用 pnpm_11、指向
      # nixos-26.05），若要 follows 需同时钉 tag；但本配置的
      # ui.dropbar-nvim / lualine sections / typescript-language-server
      # 等 API 仅存在于 tag 之后的 main，钉 tag 会 eval 失败。
      # 故不 follows，使用 nvf 自带的 nixpkgs（unstable，仅用于构建
      # nvf 自制包，不影响本仓库其余部分）。
      url = "github:notashelf/nvf";
    };

    mysecrets = {
      url = "git+ssh://git@github.com/VesperVei/nix-secrets.git?ref=main&shallow=1";
      flake = false;
    };

  };

  outputs = inputs: import ./outputs inputs;
}
