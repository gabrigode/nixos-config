{ pkgs, ... }:
{
  boot.kernelParams = [ "amdgpu.runpm=0" ];
  boot.kernelPackages = pkgs.linuxPackages_latest;
  hardware.enableRedistributableFirmware = true;
  hardware.amdgpu.initrd.enable = true;

  # services.lact.enable = true;   # opcional: fan, undervolt, power limit
}
