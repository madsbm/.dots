{ lib, ... }:

{
  options.my = {
    programs = {
      kitty = {
        enable = lib.mkOption { type = lib.types.bool; default = true; description = "Enable the kitty terminal."; };
        theme = lib.mkOption {
          type = lib.types.enum [ "Catppuccin-Mocha" "Catppuccin-Macchiato" "Catppuccin-Frappe" "Catppuccin-Latte" ];
          default = "Catppuccin-Mocha";
          description = "Kitty color theme, from the bundled kitty-themes collection.";
        };
      };

      zsh = {
        enable = lib.mkOption { type = lib.types.bool; default = true; description = "Enable zsh with Oh My Zsh and powerlevel10k."; };
        plugins = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ "git" "sudo" "docker" "kubectl" "fzf" ];
          description = "Oh My Zsh plugins to enable.";
        };
      };

      spicetify = {
        enable = lib.mkOption { type = lib.types.bool; default = true; description = "Enable Spicetify (themed Spotify)."; };
        theme = lib.mkOption { type = lib.types.enum [ "hazy" "dribbblish" "text" ]; default = "hazy"; description = "Spicetify theme to use."; };
        marketplace = lib.mkOption { type = lib.types.bool; default = false; description = "Install the Spicetify Marketplace custom app."; };
        extensions = lib.mkOption {
          type = lib.types.listOf (lib.types.enum [
            "playingSource"
            "lastfm"
            "adblock"
            "hidePodcasts"
            "betterGenres"
            "history"
            "shuffle"
            "trashbin"
          ]);
          default = [
            "playingSource"
            "lastfm"
            "adblock"
            "betterGenres"
            "history"
            "shuffle"
          ];
          description = "Spicetify extensions to enable.";
        };
      };
    };

    transparentApps = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          active = lib.mkOption { type = lib.types.numbers.between 0 1; };
          inactive = lib.mkOption { type = lib.types.numbers.between 0 1; };
          fullscreen = lib.mkOption { type = lib.types.numbers.between 0 1; default = 1.0; description = "Hyprland only."; };
        };
      });
      default = { };
      description = "Per-app window opacity on Hyprland and niri, keyed by window class / app-id.";
    };

    monitors = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          name = lib.mkOption { type = lib.types.str; };
          width = lib.mkOption { type = lib.types.int; };
          height = lib.mkOption { type = lib.types.int; };
          refresh = lib.mkOption { type = lib.types.float; };
          x = lib.mkOption { type = lib.types.int; };
          y = lib.mkOption { type = lib.types.int; };
          scale = lib.mkOption { type = lib.types.float; default = 1.0; };
          primary = lib.mkOption { type = lib.types.bool; default = false; };
          transform = lib.mkOption {
            type = lib.types.nullOr (lib.types.ints.between 0 7);
            default = null;
            description = ''
              wl_output transform: 0 = normal, 1 = 90°, 2 = 180°, 3 = 270° (clockwise),
              4-7 = the same flipped. Use 1 or 3 for a portrait-mounted monitor;
              null leaves the monitor unrotated.
            '';
          };
          vendor = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; description = "EDID vendor (`hyprctl monitors`); needed only for GDM's monitors.xml."; };
          product = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; description = "EDID product/model (`hyprctl monitors`); needed only for GDM's monitors.xml."; };
          serial = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; description = "EDID serial (`hyprctl monitors`); needed only for GDM's monitors.xml."; };
        };
      });
      default = [ ];
      description = "Monitor topology";
    };
  };
}
