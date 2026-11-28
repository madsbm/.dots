{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  programs.firefox = {
    enable = true;
    policies = {
      SearchEngines = {
        Add = [
          {
            Name = "Brave";
            URLTemplate = "https://search.brave.com/search?q={searchTerms}";
            SuggestURLTemplate = "https://search.brave.com/api/suggest?q={searchTerms}";
            IconURL = "https://search.brave.com/favicon.ico";
            Alias = "@brave";
          }
        ];
        Default = "Brave";
      };
      ExtensionSettings."uBlock0@raymondhill.net" = {
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    vscode

    brightnessctl
    libnotify

    jq
    imagemagick
    ffmpeg
    unrar
    unzip
    zip
    mpv
    imv
  ];
}
