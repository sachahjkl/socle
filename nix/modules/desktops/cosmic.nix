{
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkIf (config.socle.desktop.environment == "cosmic") {
    services.desktopManager.cosmic.enable = true;
    environment.cosmic.excludePackages = lib.mkIf config.socle.flathub.enable [pkgs.cosmic-store];
    services.displayManager.cosmic-greeter.enable = true;
  };
}
