{
  config,
  lib,
  pkgs,
  ...
}: let
  desktop = config.socle.desktop;
in {
  config = lib.mkIf (desktop.environment == "plasma") {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };
    environment = {
      plasma6.excludePackages = lib.mkIf config.socle.flathub.enable [pkgs.kdePackages.discover];
      etc = {
        "xdg/kdeglobals".text = ''
          [KDE]
          LookAndFeelPackage=${
            if desktop.dark
            then "org.kde.breezedark.desktop"
            else "org.kde.breeze.desktop"
          }
        '';
        "xdg/kscreenlockerrc".text = ''
          [Daemon]
          Autolock=${lib.boolToString (desktop.lockAfter > 0)}
          Timeout=${toString desktop.lockAfter}
        '';
      };
    };
  };
}
