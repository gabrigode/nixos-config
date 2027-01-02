{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./power.nix
    ../../modules/pkgs.nix
    ../../modules/shell
    ../../modules/gaming
    ../../modules/settings
    ../../modules/bootloader.nix
  ];

  networking.hostName = "t14";

  services.xserver.xkb = {
    layout = "br";
    variant = "thinkpad";
  };

  console.useXkbConfig = true;

  system.stateVersion = "26.11";
}
