{ inputs, lib, pkgs, ... }:

{
  imports = [
    inputs.xlibre-overlay.nixosModules.overlay-xlibre-xserver

    inputs.xlibre-overlay.nixosModules.overlay-xlibre-xf86-input-libinput
  ];

  services.xserver.enable = true;

  services.desktopManager.cinnamon.enable = true;

  services.libinput.enable = true;

  services.cinnamon.apps.enable = true;
}
