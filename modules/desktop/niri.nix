{ pkgs, ... }:

{
  programs.niri.enable = true;

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;   
  };

  services.greetd = {
    enable = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
  };

  environment.systemPackages = with pkgs; [
    xwayland-satellite   
    alacritty            
    fuzzel
    kdePackages.dolphin
    kdePackages.qtsvg
    kdePackages.kio-extras
  ];

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  
  xdg.mime.defaultApplications."inode/directory" = "org.kde.dolphin.desktop";
}





