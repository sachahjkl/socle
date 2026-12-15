# The tests that can break the design (src/md/README.md, "The first tests"): they evaluate, never switch.
{
  pkgs,
  lib,
  socleLib,
  inputs,
}: let
  # (a system layer given: the bare machine, whose own layer sets only its disks)
  sample = system:
    (socleLib.configuration ({
        inherit inputs;
        root =
          if system == null
          then ../tests/sample
          else ../tests/bare;
      }
      // lib.optionalAttrs (system != null) {inherit system;}))
  .nixosConfigurations
  .test;
  c = (sample null).config;
  names = map lib.getName c.environment.systemPackages;
  expect = what: ok:
    if ok
    then what
    else throw "socle's layers test: ${what}";
  desktopSample = template: values:
    (sample {
      socle = 1;
      template = "socle#${template}";
      inherit values;
    }).config;
  paravent = desktopSample "paravent" {socle.people.ada.admin = true;};
  paraventFamily = desktopSample "paravent" {
    socle.people = {
      ada.admin = true;
      grace.admin = false;
    };
  };
  paraventTemplate = desktopSample "paravent" {};
  withoutPapier = desktopSample "paravent" {
    socle = {
      people.ada.admin = true;
      atelier.programs.papier = false;
    };
  };
  gnomeWithPapier = desktopSample "family-desktop" {socle.atelier.programs.papier = true;};
  atelier = import ./atelier.nix {inherit inputs lib;};
  atelierNames = lib.attrNames atelier.programs;
  atelierPackages = atelier.packagesFor pkgs.stdenv.hostPlatform.system;
  atelierCount = c': name: let
    expected = atelierPackages.${name}.outPath;
  in
    lib.count (package: package.outPath == expected) c'.environment.systemPackages;
  fromentCache = import ./froment-cache.nix;
  atelierChecks = [
    (expect "Paravent installs each Atelier program once" (lib.all (name: atelierCount paravent name == 1) atelierNames))
    (expect "Paravent runs its graphical greeter for one account" (paravent.services.paravent-greeter.enable && paravent.services.paravent-greeter.users == ["ada"]))
    (expect "Paravent lists both accounts in its graphical greeter" (
      paraventFamily.services.paravent-greeter.enable
      && paraventFamily.services.greetd.enable
      && paraventFamily.systemd.services ? paravent-login
      && paraventFamily.services.paravent-greeter.users == ["ada" "grace"]
    ))
    (expect "A bare Paravent template has no greeter or per-user setup" (
      !paraventTemplate.services.paravent-greeter.enable
      && !paraventTemplate.services.greetd.enable
      && !paraventTemplate.programs.shojiwm.initConfig.enable
    ))
    (expect "Paravent uses the upstream compositor build" (
      paravent.programs.shojiwm.package.outPath == inputs.paravent.packages.${pkgs.stdenv.hostPlatform.system}.shojiwm.outPath
    ))
    (expect "Paravent defaults to its managed session" (paravent.services.displayManager.defaultSession == "shojiwm-uwsm"))
    (expect "Paravent uses the Froment binary cache" (lib.all (url: lib.elem url paravent.nix.settings.extra-substituters) fromentCache.extra-substituters))
    (expect "a person's layer removes Papier from Paravent" (!withoutPapier.socle.atelier.programs.papier && atelierCount withoutPapier "papier" == 0))
    (expect "removing Papier also removes its service and command" (!(withoutPapier.systemd.user.services ? paravent-clipboard) && withoutPapier.services.paravent.environment.PARAVENT_CLIPBOARD == ""))
    (expect "GNOME installs no Atelier programs by default" (lib.all (name: !c.socle.atelier.programs.${name} && atelierCount c name == 0) atelierNames))
    (expect "Papier can be added with GNOME" (gnomeWithPapier.services.desktopManager.gnome.enable && atelierCount gnomeWithPapier "papier" == 1))
  ];
  flathubDefaults = [
    (expect "GNOME leaves Flathub off in an existing system" (!c.socle.flathub.enable && !c.services.flatpak.enable && !(c.environment.etc ? "flatpak/remotes.d/flathub.flatpakrepo")))
  ];
  flathubDesktops = ["family-desktop" "gaming" "developer" "paravent"];
  flathubChecks = map (name: let
    desktop = desktopSample name {socle.flathub.enable = true;};
    storeNames = lib.filter (p: builtins.elem p ["bazaar" "cosmic-store" "discover" "gnome-software"]) (map lib.getName desktop.environment.systemPackages);
  in
    expect "${name} uses only Bazaar and has Flatpak portals" (
      desktop.services.flatpak.enable
      && desktop.xdg.portal.enable
      && desktop.environment.etc."flatpak/remotes.d/flathub.flatpakrepo".source == ./flathub.flatpakrepo
      && storeNames == ["bazaar"]
    ))
  flathubDesktops;
  # (every check evaluated when the derivation is: its name holds them all)
  layers = [
    (expect "the person removes the template's VLC" (!(builtins.elem "vlc" names)))
    (expect "the template's Firefox stays" (builtins.elem "firefox" names))
    (expect "the person adds mpv" (builtins.elem "mpv-with-scripts" names))
    (expect "the modules' packages stay (nano)" (builtins.elem "nano" names))
    (expect "the template's desktop is GNOME" (c.socle.desktop.environment == "gnome"))
    (expect "ada administers the machine" (builtins.elem "wheel" c.users.users.ada.extraGroups))
    (expect "the machine's layer adds to ada's groups" (builtins.elem "docker" c.users.users.ada.extraGroups))
    (expect "root stays" (c.users.users ? root))
    (expect "the modules' system users stay (nixbld1)" (c.users.users ? nixbld1))
    (expect "the template's printing is on" c.services.printing.enable)
    (expect "ada logs in by itself" (c.services.displayManager.autoLogin.user == "ada"))
    (expect "the revision is the layers' hash" (builtins.stringLength c.socle.revision == 64))
    (expect "every system uses the Froment binary cache" (lib.all (url: builtins.elem url c.nix.settings.extra-substituters) fromentCache.extra-substituters && lib.all (key: builtins.elem key c.nix.settings.extra-trusted-public-keys) fromentCache.extra-trusted-public-keys))
    (expect "pkexec can run the helper as root" (c.security.wrappers.pkexec.enable && c.security.wrappers.pkexec.setuid))
    (expect "a previously installed system keeps its 26.05 state version" (c.system.stateVersion == "26.05"))
  ];
  # a home (tests/home): its template's tools, the person's own app, one the person removed, the layers' hash
  homeOf = system:
    (socleLib.configuration ({
        inherit inputs;
        root = ../tests/home;
      }
      // lib.optionalAttrs (system != null) {inherit system;}))
    .homeConfigurations
    .ada;
  home = (homeOf null).activationPackage;
  # a template saved by socle (tests/template: what the export writes), started from as an input named mine
  exported = socleLib.configuration {
    inputs = inputs // {mine = (import ../tests/template/flake.nix).outputs {};};
    root = ../tests/bare;
    system = {
      socle = 1;
      template = "mine#my-desktop";
      values = {};
    };
  };
  exportedNames = map lib.getName exported.nixosConfigurations.test.config.environment.systemPackages;
  exportedChecks = [
    (expect "the saved template's app is there (krita)" (builtins.elem "krita" exportedNames))
    (expect "its parent's app is there (firefox)" (builtins.elem "firefox" exportedNames))
    (expect "its setting holds (no printing)" (!exported.nixosConfigurations.test.config.services.printing.enable))
    (expect "the gallery lists it" (builtins.any (g: g.ref == "mine#my-desktop") exported.socleInfo.test.gallery))
    (expect "the gallery names the desktops used in its previews" (builtins.any (
        g: g.ref == "socle#developer" && g.desktop == "cosmic"
      )
      exported.socleInfo.test.gallery))
  ];
  # every template, of its target: it evaluates to a derivation (a system's without the socle program: the eject)
  templates = lib.mapAttrsToList (name: t: let
    layer = {
      socle = 1;
      template = "socle#${name}";
      values = {};
    };
  in
    builtins.unsafeDiscardStringContext (
      if t.target == "home"
      then (homeOf layer).activationPackage.drvPath
      else (sample layer).config.system.build.toplevel.drvPath
    ))
  inputs.self.socleTemplates;
in {
  layers = pkgs.writeText "socle-layers" (lib.concatStringsSep "\n" (layers ++ exportedChecks ++ atelierChecks ++ flathubDefaults ++ flathubChecks));
  templates = pkgs.writeText "socle-templates" (lib.concatStringsSep "\n" templates);
  homes = pkgs.runCommand "socle-homes" {} ''
    p=${home}/home-path/bin
    test -e $p/hello || { echo "the person's app is missing"; exit 1; }
    test -e $p/rg || { echo "the template's ripgrep is missing"; exit 1; }
    ! test -e $p/just || { echo "the template's just, removed by the person, stays"; exit 1; }
    ! test -e $p/gh || { echo "GitHub's tool, turned off by the person, stays"; exit 1; }
    test -e $p/socle || { echo "socle is not in the home"; exit 1; }
    test "$(wc -c < ${home}/socle-revision)" = 64 || { echo "the revision is not the layers' hash"; exit 1; }
    test -x ${home}/activate
    test '${(homeOf null).config.home.stateVersion}' = 26.05
    touch $out
  '';
}
