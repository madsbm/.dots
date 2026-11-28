{ config, lib, inputs, ... }:

{
  imports = [ inputs.serpantinum.nixosModules.default ];

  config = lib.mkIf (lib.elem config.my.wm [ "hyprland" "niri" ]) {
    programs.serpantinum.enable = true;

    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
