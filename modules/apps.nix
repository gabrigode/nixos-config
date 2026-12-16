{ pkgs, pkgs-unstable, ... }:
{
  services.flatpak.enable = true;
  
  programs.obs-studio.enable = true;

  environment.systemPackages = with pkgs; [
    google-chrome
    claude-code
    git
    ripgrep
    telegram-desktop
    zip
    unzip
    p7zip
    unrar
    file-roller
  ] ++ [
    pkgs-unstable.discord-canary
  ];
}
