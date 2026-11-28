{ pkgs, stateVersion, ... }:

let
  portraitHeight = 2048;
  centerY = h: (portraitHeight - h) / 2;
in
{
  imports = [
    ../../modules/home-manager/common.nix
  ];

  my.monitors = [
    { name = "DP-2"; width = 2560; height = 1440; refresh = 99.946; x = 0; y = 0; scale = 1.25; transform = 1; vendor = "DEL"; product = "DELL P2425D"; serial = "93X00C4"; }
    { name = "DP-3"; width = 2560; height = 1440; refresh = 99.946; x = 1152; y = centerY 1152; scale = 1.25; primary = true; vendor = "DEL"; product = "DELL P2425D"; serial = "76X00C4"; }
    { name = "DP-1"; width = 1920; height = 1080; refresh = 60.0; x = 3200; y = centerY 1080; scale = 1.0; vendor = "MSI"; product = "MSI MAG241C"; serial = "0x000001e0"; }
  ];

  my.transparentApps = {
    spotify = { active = 0.80; inactive = 0.78; };
    code = { active = 0.92; inactive = 0.88; };
    kitty = { active = 0.85; inactive = 0.72; };
    firefox = { active = 1.0; inactive = 0.90; };
  };

  my.keybinds.launcher.key = "Mod+R";
  my.keybinds.reload.key = "Mod+Shift+R";

  programs.serpantinum.settings.wallpaperDir = "~/Pictures/wallpapers/images";

  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    name = "DMZ-White";
    package = pkgs.vanilla-dmz;
    size = 24;
  };

  programs.git.settings.user = {
    name = "Mads";
    email = "madsbechmortensen@hotmail.dk";
  };

  home.stateVersion = stateVersion;
}