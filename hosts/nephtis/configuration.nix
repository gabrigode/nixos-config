{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./gpu.nix
    ./disks.nix
    ./samba.nix
    ../../modules/apps.nix
    ../../modules/gaming.nix
    ../../modules/shell
    ../../services
    ../../modules/gaming
    ../../modules/settings
  ];

  boot.loader = {
    systemd-boot.enable = false;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      device = "nodev";
      useOSProber = true;
      efiSupport = true;
      theme = ../../themes/grub/Miku-Dating-Sim;
      splashImage = null;
      extraInstallCommands = ''
         ${pkgs.gnused}/bin/sed -i -E '/--class/! s/^(menuentry "NixOS - .*") +\{$/\1 --class nixos {/' /boot/grub/grub.cfg
      '';
    };
  };

  networking.hostName = "nephtis";

  hardware.enableRedistributableFirmware = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  console.useXkbConfig = true;

  system.stateVersion = "26.11";
}
