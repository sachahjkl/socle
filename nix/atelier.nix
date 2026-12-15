{
  inputs,
  lib,
}: let
  catalogue = builtins.fromJSON (builtins.readFile ../assets/atelier.json);
  programs = lib.listToAttrs (map (program: lib.nameValuePair program.name program) catalogue);
in {
  inherit programs;
  packagesFor = system: lib.mapAttrs (name: _: inputs.${name}.packages.${system}.default or null) programs;
}
