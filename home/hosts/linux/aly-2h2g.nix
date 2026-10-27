{ pkgs, llm-agents, ... }:
{
  imports = [
    ../../linux/low_config.nix
    ../../base/tui/net/frp
    ../../base/tui/net/openconnect
  ];

  home.packages = [
    llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode
  ];
}
