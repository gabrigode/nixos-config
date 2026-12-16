{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./gpu.nix
    ./disks.nix
    ./samba.nix
    ../../modules/common.nix
    ../../modules/apps.nix
    ../../modules/gaming.nix
    ../../modules/desktop/niri.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nephtis";
  
  services.xserver.xkb = {
    layout = "us";
    variant = "euro";
  };

  console.useXkbConfig = true;

  system.stateVersion = "26.11";
}
