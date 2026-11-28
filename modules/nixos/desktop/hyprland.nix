{ config, lib, username, ... }:

{
  config = lib.mkIf (config.my.wm == "hyprland") {
    programs.hyprland.enable = true;

    home-manager.users."${username}".imports = [ ../../home-manager/desktop/hyprland.nix ];
  };
}
