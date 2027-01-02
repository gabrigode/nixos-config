{ inputs, pkgs, ... }:
{
  environment.systemPackages = (with pkgs; [
    mangohud
    faugus-launcher
    zenity
  ]) ++ [
    inputs.recomplauncher.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
