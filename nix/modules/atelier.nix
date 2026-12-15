{inputs}: {
  config,
  lib,
  pkgs,
  ...
}: let
  atelier = import ../atelier.nix {inherit inputs lib;};
  paravent = config.socle.desktop.environment == "paravent";
  system = pkgs.stdenv.hostPlatform.system;
  selected = lib.filterAttrs (name: _: config.socle.atelier.programs.${name}) (atelier.packagesFor system);
  packages = lib.filterAttrs (_: package: package != null) selected;
in {
  options.socle.atelier.programs = lib.mapAttrs (_: program:
    lib.mkOption {
      type = lib.types.bool;
      default = false;
      defaultText = lib.literalMD "Enabled by default with Paravent.";
      inherit (program) description;
    })
  atelier.programs;

  config = lib.mkMerge [
    {
      socle.ui.pages.apps.options = map (name: "socle.atelier.programs.${name}") (lib.attrNames atelier.programs);
      assertions =
        lib.mapAttrsToList (name: package: {
          assertion = package != null;
          message = "Atelier does not provide ${atelier.programs.${name}.title} for ${system}. Turn off socle.atelier.programs.${name}.";
        })
        selected;
      _module.args.atelierPackages = packages;
      environment.systemPackages = lib.mkIf (!paravent) (lib.attrValues packages);
      nix.settings = lib.mkIf (paravent || selected != {}) (import ../froment-cache.nix);
    }
    (lib.mkIf paravent {
      # A system or machine layer can turn off each program separately.
      socle.atelier.programs = lib.mapAttrs (_: _: lib.mkDefault true) atelier.programs;
    })
  ];
}
