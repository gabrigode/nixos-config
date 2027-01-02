{ pkgs, ... }:
{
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
}
