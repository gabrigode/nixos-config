{ pkgs, lib, ... }:
let
  # Bibliotecas para binários genéricos de 32 bits (ex.: cvx-port / recvx).
  # O nix-ld do NixOS só cobre 64 bits; aqui ligamos o equivalente i686.
  p32 = pkgs.pkgsi686Linux;
  nix-ld-libraries-32 = p32.buildEnv {
    name = "nix-ld-libraries-32";
    pathsToLink = [ "/lib" ];
    ignoreCollisions = true;
    paths = map lib.getLib (with p32; [
      stdenv.cc.cc
      alsa-lib
      libpulseaudio
      libglvnd
      libdecor
      wayland
      libxkbcommon
      vulkan-loader
      systemd
      dbus
      libx11
      libxcursor
      libxext
      libxfixes
      libxi
      libxrandr
      libxscrnsaver
      libxtst
    ]);
  };
in
{
  environment.systemPackages = with pkgs; [
    mangohud
    faugus-launcher
    zenity # seletor de arquivos usado por jogos SDL (ex.: escolher a ISO)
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

  # nix-ld de 32 bits em /lib/ld-linux.so.2
  environment.ldso32 = "${p32.nix-ld}/libexec/nix-ld";
  environment.sessionVariables = {
    NIX_LD_i686_linux = p32.stdenv.cc.bintools.dynamicLinker;
    NIX_LD_LIBRARY_PATH_i686_linux = "${nix-ld-libraries-32}/lib";
  };
}
