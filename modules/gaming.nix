{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    faugus-launcher
    pcsx2
    flycast
  ];

  programs.nix-ld = {
   enable = true;
   libraries = with pkgs; [
     SDL2
     libGL
     zlib
     stdenv.cc.cc.lib
     wayland
     libxkbcommon
     alsa-lib
     vulkan-loader
    ];
  };
}
