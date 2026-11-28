{ pkgs, ... }:

{
  programs.serpantinum = {
    enable = true;
    systemd.enable = false;
    settings.theme.apps = [ "kitty" "gtk" "qt" "fastfetch" "fzf" "firefox" "claude-code" ];
  };

  services.cliphist.enable = true;

  xdg.configFile."serpantinum/matugen/apps/fastfetch".source = ./fastfetch;

  qt = {
    enable = true;
    platformTheme.name = "qtct";
  };

  home.packages = with pkgs; [
    adw-gtk3
    wl-clipboard
    xdg-utils
    xhost
  ];
}
