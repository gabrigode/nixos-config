{ pkgs, ... }:
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    epiphany
  ];

  environment.systemPackages = with pkgs; [
    gnome-tweaks
  ];
}
