{ pkgs, ... }:
{
  # The module already adds zlib, libstdc++ (stdenv.cc.cc), systemd (libudev), openssl, etc.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # graphics (libGL/libEGL come from libglvnd and use the mesa driver in /run/opengl-driver)
    libGL
    vulkan-loader

    # SDL / audio
    sdl2-compat
    alsa-lib
    libpulseaudio

    # wayland
    wayland
    libdecor
    libxkbcommon

    # X11 (XWayland fallback)
    libx11
    libxcb
    libxcursor
    libxi
    libxrender
    libxext
    libxrandr
    libxfixes

    # nier-launcher
    dbus

    openal
  ];
}
