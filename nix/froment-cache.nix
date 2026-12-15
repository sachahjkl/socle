let
  cache = builtins.fromJSON (builtins.readFile ../assets/froment-cache.json);
in {
  extra-substituters = [cache.url];
  extra-trusted-public-keys = [cache.key];
}
