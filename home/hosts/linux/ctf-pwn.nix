{ lib, ... }: {
  imports = [
    ../../linux/tui.nix
    ../../base/tui/net/frp
    ../../base/tui/net/openconnect
  ];

  xdg.configFile."tmux".source = lib.mkForce ./special/tmux;
}
