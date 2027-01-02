{ pkgs, ... }:
{
  services.flatpak.enable = true;

  programs.obs-studio.enable = true;
  programs.firefox.enable = true;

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
    qbittorrent
    discord-canary
    zed-editor
    python3
  ];
}
