{ pkgs, ... }:

{
  programs.niri.enable = true;

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    enableDynamicTheming = true;   
  };

  services.greetd = {
    enable = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
  };
 
  environment.systemPackages = with pkgs; [
    xwayland-satellite   
    kdePackages.dolphin
    kdePackages.kio
    kdePackages.kio-fuse
    kdePackages.kio-extras
    kdePackages.dolphin-plugins
    ghostty
    adw-gtk3
    (papirus-icon-theme.override { color = "violet"; })            
  ];

  services.gvfs.enable = true;
  services.udisks2.enable = true;

  xdg.mime.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";

  programs.dconf.enable = true;
  
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };
}





