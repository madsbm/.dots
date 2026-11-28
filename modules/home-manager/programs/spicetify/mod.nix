{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.my.programs.spicetify;
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  theme = import ./hazy { inherit pkgs; };
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.spicetify-cli ];

    programs.spicetify = {
      enable = true;
      inherit theme;
      enabledCustomApps = lib.optional cfg.marketplace spicePkgs.apps.marketplace;
      enabledExtensions = map (name: spicePkgs.extensions.${name}) cfg.extensions;
      alwaysEnableDevTools = true;
    };
  };
}
