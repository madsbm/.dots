{ pkgs, inputs, ... }:

{
  services.hardware.openrgb = {
    enable = true;
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.openrgb;
    motherboard = "intel";
    startupProfile = "White";
  };
}
