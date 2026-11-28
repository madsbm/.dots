{
  stateVersion,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/nixos/profiles/desktop.nix

    ../../modules/nixos/hardware/nvidia.nix
    ../../modules/nixos/hardware/fans.nix
    ../../modules/nixos/hardware/rgb.nix
  ];

  # my.wm = "niri";

  my.wm = "hyprland";

  boot.loader = {
    grub = {
      enable = true;
      useOSProber = true;
      efiSupport = true;
      device = "nodev";
    };

    timeout = null;
  };

  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = stateVersion;
}
