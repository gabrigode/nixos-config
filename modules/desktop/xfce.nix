{ inputs, pkgs, ... }:

let
  horizon-themes = pkgs.callPackage ../../packages/horizon-themes { inherit inputs; };
in
{
  imports = [
    inputs.xlibre-overlay.nixosModules.overlay-xlibre-xserver

    inputs.xlibre-overlay.nixosModules.overlay-xlibre-xf86-input-libinput
  ];

  services.xserver.enable = true;

  services.xserver.desktopManager.xfce.enable = true;

  services.displayManager.defaultSession = "xfce";

  services.libinput.enable = true;

  programs.thunar.plugins = with pkgs; [
    thunar-archive-plugin
    thunar-volman
  ];

  environment.systemPackages = with pkgs; [
    xfce4-whiskermenu-plugin
    xfce4-pulseaudio-plugin
    xfce4-screenshooter

    horizon-themes # Arc-Horizon (GTK) + Papirus-Horizon (icons)
    arc-theme # Arc-Dark for the xfwm4 window borders (Arc-Horizon has none)
  ];

  # Only applied in this specialisation; xsettings.xml is also isolated by
  # ./profile-isolation.nix, so none of this leaks into the other desktops.
  home-manager.users.gab = {
    xfconf.settings = {
      xsettings = {
        "Net/ThemeName" = "Arc-Horizon";
        "Net/IconThemeName" = "Papirus-Horizon";
      };
      xfwm4 = {
        "general/theme" = "Arc-Dark";
      };
      xfce4-panel = {
        # the default "Applications" button becomes the Whisker Menu
        "plugins/plugin-1" = "whiskermenu";
      };
      xfce4-keyboard-shortcuts = {
        "commands/custom/Super_L" = "xfce4-popup-whiskermenu";
      };
    };
  };
}
