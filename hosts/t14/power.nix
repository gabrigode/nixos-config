{ pkgs, ... }:
{
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-media-driver vpl-gpu-rt ];
  };

  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  hardware.enableRedistributableFirmware = true;

  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  services.fwupd.enable = true;

  services.fprintd.enable = true;
  security.pam.services.greetd.fprintAuth = false;
}
