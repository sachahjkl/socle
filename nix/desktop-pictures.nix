{
  pkgs,
  lib,
}: let
  # See the pinned Nixpkgs tests plasma6.nix and gnome.nix for the login setup.
  capture = desktop: {
    session,
    program,
    settings,
    dark,
    args ? "/home/demo",
    windowText ? "Documents",
    display ? "wayland-1",
    closeOverview ? false,
    readyText ? "",
  }:
    pkgs.testers.runNixOSTest {
      name = "socle-picture-${desktop}";
      enableOCR = true;
      nodes.machine = {
        imports = [settings];
        users.users.demo = {
          isNormalUser = true;
          uid = 1000;
          description = "Demo";
        };
        services.displayManager = {
          defaultSession = session;
          autoLogin = {
            enable = true;
            user = "demo";
          };
        };
        virtualisation = {
          memorySize = 4096;
          cores = 4;
          qemu.options = ["-vga none" "-device virtio-vga,xres=1280,yres=800"];
        };
      };
      testScript = ''
        from datetime import timedelta

        machine.wait_for_file("/run/user/1000/${display}", timeout=timedelta(minutes=2))
        machine.wait_for_file("/run/user/1000/bus", timeout=timedelta(minutes=2))
        def run(command):
            return ("runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 "
                    "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus "
                    "WAYLAND_DISPLAY=${display} " + command)

        machine.succeed(run("mkdir -p /home/demo/Documents /home/demo/Music /home/demo/Pictures /home/demo/Videos"))
        machine.wait_until_succeeds(run(${builtins.toJSON dark}), timeout=timedelta(minutes=1))
        ${lib.optionalString (readyText != "") ''
          machine.wait_for_text(${builtins.toJSON readyText}, timeout=timedelta(minutes=2))
        ''}
        machine.succeed(run("systemd-run --user --collect --setenv=WAYLAND_DISPLAY=${display} -- ${program} ${args}"))
        machine.wait_for_text(${builtins.toJSON windowText}, timeout=timedelta(minutes=2))
        ${lib.optionalString closeOverview ''
          machine.send_key("esc")
          machine.wait_for_text("Documents", timeout=timedelta(seconds=30))
        ''}
        machine.screenshot("desktop")
      '';
    };
in {
  plasma = capture "plasma" {
    session = "plasma";
    program = lib.getExe pkgs.kdePackages.dolphin;
    dark = "${lib.getExe' pkgs.kdePackages.plasma-workspace "plasma-apply-lookandfeel"} -a org.kde.breezedark.desktop";
    settings = {
      services = {
        xserver.enable = true;
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
      };
      environment.etc."xdg/kdeglobals".text = ''
        [KDE]
        LookAndFeelPackage=org.kde.breezedark.desktop
        [General]
        ColorScheme=BreezeDark
      '';
    };
  };
  gnome = capture "gnome" {
    session = "gnome";
    display = "wayland-0";
    closeOverview = true;
    program = lib.getExe pkgs.nautilus;
    dark = let
      gsettings = lib.getExe' pkgs.glib "gsettings";
      wallpaper = "${pkgs.gnome-backgrounds}/share/backgrounds/gnome/adwaita-d.jxl";
    in "sh -c '${gsettings} set org.gnome.desktop.interface color-scheme prefer-dark && ${gsettings} set org.gnome.desktop.background picture-uri-dark file://${wallpaper}'";
    settings = {
      services.displayManager.gdm.enable = true;
      services.desktopManager.gnome.enable = true;
      environment.gnome.excludePackages = [pkgs.gnome-tour];
    };
  };
  cosmic = capture "cosmic" {
    session = "cosmic";
    program = lib.getExe pkgs.cosmic-settings;
    args = "";
    windowText = "Appearance";
    readyText = "Workspaces";
    dark = "bash -c 'mkdir -p ~/.config/cosmic/com.system76.CosmicTheme.Mode/v1; echo true > ~/.config/cosmic/com.system76.CosmicTheme.Mode/v1/is_dark'";
    settings = {
      services = {
        xserver.enable = true;
        desktopManager.cosmic = {
          enable = true;
          showExcludedPkgsWarning = false;
        };
        displayManager.sddm.enable = true;
      };
      environment.cosmic.excludePackages = [pkgs.cosmic-initial-setup];
      environment.sessionVariables = {
        # The virtual display does not composite hardware overlay planes reliably.
        COSMIC_DISABLE_DIRECT_SCANOUT = "1";
        COSMIC_DISABLE_OVERLAY_SCANOUT = "1";
      };
    };
  };
}
