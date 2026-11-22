{
  nix.enable = false;
  nix.settings.auto-optimise-store = false;
  nix.gc.automatic = false;
  system.stateVersion = 5;

  # The nix daemon (/Library/LaunchDaemons/org.nixos.nix-daemon.plist, managed
  # by the lix installer, not nix-darwin) is a launchd system service: it
  # ignores shell and macOS system proxies. Inject Surge proxy env vars into
  # its plist on every activation so cache downloads are visible to Surge.
  system.activationScripts.nixDaemonProxy.text = ''
    plist=/Library/LaunchDaemons/org.nixos.nix-daemon.plist
    if [ -f "$plist" ]; then
      /usr/libexec/PlistBuddy -c "Delete :EnvironmentVariables" "$plist" 2>/dev/null || true
      /usr/libexec/PlistBuddy -c "Add :EnvironmentVariables dict" \
        -c "Add :EnvironmentVariables:https_proxy string http://127.0.0.1:6152" \
        -c "Add :EnvironmentVariables:http_proxy string http://127.0.0.1:6152" \
        "$plist"
      launchctl kickstart -k system/org.nixos.nix-daemon || true
    fi
  '';
}
