{ pkgs, ... }:
{
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libGL
    vulkan-loader
    sdl2-compat
    alsa-lib
    libpulseaudio
    wayland
    libdecor
    libxkbcommon
    libx11
    libxcb
    libxcursor
    libxi
    libxrender
    libxext
    libxrandr
    libxfixes
    dbus
    openal
  ];
}
