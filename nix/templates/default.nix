# socle's own templates (src/md/data/templates.md): a layer of values each, a title, what it is, the one it extends,
# and its target (src/md/data/targets.md): a whole system, or a home.
let
  system = t: t // {target = "system";};
  home = t: t // {target = "home";};
  desktopOf = t: let
    layer = builtins.fromJSON (builtins.readFile t.layer);
    parent = builtins.match "socle#(.+)" (t.parent or "");
  in
    layer.values.socle.desktop.environment or (
      if parent == null
      then "none"
      else desktopOf templates.${builtins.head parent}
    );
  templates = {
    paravent = system {
      title = "Paravent";
      description = "A complete desktop with Firefox and the nine Atelier apps.";
      picture = "paravent";
      layer = ./paravent.json;
    };
    family-desktop = system {
      title = "Family desktop";
      description = "A browser, an office suite, games and printing, for the whole family.";
      picture = "users";
      layer = ./family-desktop.json;
    };
    gaming = system {
      title = "Gaming machine";
      description = "Steam, controllers, the Plasma desktop.";
      picture = "gamepad-2";
      parent = "socle#family-desktop";
      layer = ./gaming.json;
    };
    developer = system {
      title = "Developer workstation";
      description = "Editors, containers, Git and the usual tools of a developer, on COSMIC.";
      picture = "code-2";
      layer = ./developer.json;
    };
    home-server = system {
      title = "Home server";
      description = "Photos, films and files for the household, reached over SSH and the local network. No desktop.";
      picture = "server";
      layer = ./home-server.json;
    };
    minimal = system {
      title = "Minimal";
      description = "A system that starts, a network, an account. Everything else is your choice.";
      picture = "terminal";
      layer = ./minimal.json;
    };
    home-developer = home {
      title = "A developer's terminal";
      description = "Git and GitHub's tool, a prompt, direnv, and the searching tools of the command line.";
      picture = "terminal";
      layer = ./home-developer.json;
    };
    home-minimal = home {
      title = "Just my apps";
      description = "Your apps and socle, nothing else. Everything else is your choice.";
      picture = "package";
      layer = ./home-minimal.json;
    };
  };
in
  builtins.mapAttrs (_: t: t // {desktop = desktopOf t;}) templates
