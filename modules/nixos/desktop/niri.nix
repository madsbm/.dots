{ config, lib, username, ... }:

{
  config = lib.mkIf (config.my.wm == "niri") {
    programs.niri.enable = true;

    home-manager.users."${username}".imports = [ ../../home-manager/desktop/niri.nix ];
  };
}
