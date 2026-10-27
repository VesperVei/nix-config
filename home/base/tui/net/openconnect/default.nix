{ pkgs, ... }: {
  home.packages = with pkgs; [
    openconnect # Cisco AnyConnect / ocserv 兼容的 VPN 客户端
  ];
}
