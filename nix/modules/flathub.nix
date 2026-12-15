{
  config,
  lib,
  pkgs,
  ...
}: let
  flatpak = lib.getExe' config.services.flatpak.package "flatpak";
in {
  options.socle.flathub.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Install the Flathub app store. Turning it off keeps installed apps and their data on disk.";
  };

  config = lib.mkMerge [
    {socle.ui.pages.apps.options = ["socle.flathub.enable"];}
    (lib.mkIf config.socle.flathub.enable {
      services.flatpak.enable = true;
      environment.systemPackages = [pkgs.bazaar];
      # Flatpak imports this remote and its key on first use, including offline.
      environment.etc."flatpak/remotes.d/flathub.flatpakrepo".source = ../flathub.flatpakrepo;

      xdg.portal = lib.mkIf (config.socle.desktop.environment == "none") {
        enable = true;
        extraPortals = [pkgs.xdg-desktop-portal-gtk];
        config.common.default = ["gtk"];
      };

      systemd.timers.socle-flatpak-update = {
        description = "Schedule updates of system Flatpak apps";
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "1h";
        };
      };
      systemd.services.socle-flatpak-update = {
        description = "Update system Flatpak apps";
        unitConfig.ConditionPathExists = "/var/lib/flatpak/repo";
        serviceConfig = {
          Type = "oneshot";
          # Skip a scheduled run offline without putting the service in the failed state.
          ExecCondition = "${lib.getExe pkgs.curl} -fsSI --max-time 8 https://dl.flathub.org/repo/summary";
          ExecStart = "${flatpak} update --system --noninteractive --assumeyes";
        };
      };
    })
  ];
}
