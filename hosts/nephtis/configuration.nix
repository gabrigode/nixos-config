{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./gpu.nix
    ./disks.nix
    ../../modules/pkgs.nix
    ../../modules/shell
    ../../services
    ../../modules/gaming
    ../../modules/settings
    ../../modules/bootloader.nix
  ];

  networking.hostName = "nephtis";

  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  console.useXkbConfig = true;

  system.stateVersion = "26.11";
}
