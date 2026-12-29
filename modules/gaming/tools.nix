{ pkgs, lib, ... }:
{
  environment.systemPackages = with pkgs; [
    mangohud
    faugus-launcher
    zenity
  ];
}
