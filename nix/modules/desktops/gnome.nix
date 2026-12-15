{
  config,
  lib,
  ...
}: let
  desktop = config.socle.desktop;
in {
  config = lib.mkIf (desktop.environment == "gnome") {
    services.desktopManager.gnome.enable = true;
    services.displayManager.gdm.enable = true;
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/interface".color-scheme =
            if desktop.dark
            then "prefer-dark"
            else "default";
          "org/gnome/desktop/session".idle-delay = lib.gvariant.mkUint32 (desktop.lockAfter * 60);
          "org/gnome/desktop/screensaver".lock-enabled = desktop.lockAfter > 0;
        };
      }
    ];
  };
}
