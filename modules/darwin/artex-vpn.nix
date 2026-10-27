{
  config,
  pkgs,
  ...
}:
let
  configPath = config.age.secrets."artex-vpn.ovpn".path;
in
{
  environment.systemPackages = [ pkgs.openvpn ];

  launchd.daemons.artex-vpn = {
    path = [ pkgs.openvpn ];
    command = ''
      ${pkgs.openvpn}/bin/openvpn \
        --config ${configPath} \
        --writepid /var/run/artex-vpn.pid
    '';
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = {
        SuccessfulExit = false;
        Crashed = true;
      };
      ProcessType = "Interactive";
      StandardOutPath = "/var/log/artex-vpn.log";
      StandardErrorPath = "/var/log/artex-vpn.log";
      ThrottleInterval = 10;
    };
  };
}
