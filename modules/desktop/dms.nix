{ pkgs, ... }:
{
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = false;
    enableDynamicTheming = true;
  };

  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "mangowc";
  };

  environment.systemPackages = with pkgs; [
    ghostty
    nautilus
    kdePackages.dolphin
    kdePackages.kio
    kdePackages.kio-fuse
    kdePackages.kio-extras
    kdePackages.dolphin-plugins
    adw-gtk3
    (papirus-icon-theme.override { color = "violet"; })
  ];

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.gnome.gnome-keyring.enable = true;
  programs.dconf.enable = true;

  xdg.mime.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };
}
