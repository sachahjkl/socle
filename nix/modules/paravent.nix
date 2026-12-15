{inputs}: {
  atelierPackages,
  config,
  lib,
  pkgs,
  ...
}: let
  desktop = config.socle.desktop;
  # socle.people declares only normal users. Evaluating users.users here would also pull in greetd's account.
  accounts = lib.attrNames config.socle.people;
  hasAccounts = config.services.paravent.users != [];
  terminal =
    if atelierPackages ? ardoise
    then lib.getExe atelierPackages.ardoise
    else lib.getExe pkgs.foot;
  monitor = lib.getExe pkgs.gnome-system-monitor;
  files = lib.getExe pkgs.thunar;
  roles = {
    clipboard = "papier";
    fileManager = "classeur";
    screenCapture = "cliche";
    taskManager = "inspecteur";
  };
in {
  imports = [inputs.paravent.nixosModules.default];

  config = lib.mkIf (desktop.environment == "paravent") {
    # ShojiWM requires an account for per-user setup. A bare template has none yet.
    programs.shojiwm.initConfig.enable = lib.mkIf (!hasAccounts) (lib.mkForce false);
    assertions = [
      {
        assertion = !config.services.displayManager.autoLogin.enable;
        message = "Paravent uses greetd. Turn off services.displayManager.autoLogin.enable in custom Nix.";
      }
    ];
    services = {
      displayManager.defaultSession = "shojiwm-uwsm";
      paravent-greeter.enable = hasAccounts;
      paravent = {
        enable = true;
        users = accounts;
        gtkTheme.name =
          if desktop.dark
          then "Kernel-dark"
          else "Kernel";
        environment.PARAVENT_TERMINAL = terminal;
        fileManagerEntry = lib.mkIf (!(atelierPackages ? classeur)) "thunar.desktop";
        programs = lib.mkMerge [
          (lib.mapAttrs (_: name: {package = atelierPackages.${name} or null;}) roles)
          {
            clipboard.command = lib.mkIf (!(atelierPackages ? papier)) "";
            fileManager.command = lib.mkIf (!(atelierPackages ? classeur)) files;
            taskManager.command = lib.mkIf (!(atelierPackages ? inspecteur)) monitor;
            systemMonitor.command = lib.mkIf (!(atelierPackages ? inspecteur)) monitor;
          }
        ];
      };
    };
    environment.systemPackages =
      lib.attrValues (removeAttrs atelierPackages (lib.attrValues roles))
      ++ lib.optional (!(atelierPackages ? ardoise)) pkgs.foot
      ++ lib.optional (!(atelierPackages ? classeur)) pkgs.thunar
      ++ lib.optional (!(atelierPackages ? inspecteur)) pkgs.gnome-system-monitor;
  };
}
