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

    # Neovim 分布式框架：声明式模块替代手写 lazy.nvim 配置
    nvf = {
      # v26.07 需要较新 nixpkgs（pnpm_12 等），本仓库 26.05 稳定版不满足，
      # 故不 follows，使用 nvf 自带的 nixpkgs（unstable）。
      url = "github:notashelf/nvf";
    };

    mysecrets = {
      url = "git+ssh://git@github.com/VesperVei/nix-secrets.git?ref=main&shallow=1";
      flake = false;
    };

  };

  outputs = inputs: import ./outputs inputs;
}
