{ lib, ... }:

{
  options.my.wm = lib.mkOption {
    type = lib.types.enum [ "niri" "hyprland" "gnome" ];
    default = "niri";
    description = "Window manager / compositor to use.";
  };

  options.my.noHardwareCursors = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      Render the cursor in software instead of on a hardware cursor plane, in
      Hyprland, niri and GNOME/GDM. Works around an NVIDIA KMS bug where rapid
      cursor-plane imports (e.g. crossing monitors with different scales) fail
      to map GPU memory ("Failed to map NvKmsKapiMemory") and crash the
      compositor with an Xid 31 MMU fault.
    '';
  };

  options.my.boot.plymouth = {
    enable = lib.mkOption { type = lib.types.bool; default = true; description = "Enable the Plymouth boot splash."; };
    theme = lib.mkOption {
      type = lib.types.enum [ "bgrt" "catppuccin-mocha" "catppuccin-macchiato" "catppuccin-frappe" "catppuccin-latte" "cuts_alt" ];
      default = "cuts_alt";
      description = "Plymouth theme to use.";
    };
  };
}
