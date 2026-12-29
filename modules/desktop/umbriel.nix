{ config, pkgs, ... }:
{
  programs.umbriel.enable = true;

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.keyboard = { inherit (config.services.xserver.xkb) layout variant; };
  };

  environment.systemPackages = with pkgs; [
    ghostty
    nautilus
    adw-gtk3
    kdePackages.breeze
    (papirus-icon-theme.override { color = "violet"; })
  ];

  qt = {
    enable = true;
    platformTheme = "kde";
  };
  environment.etc."xdg/kdeglobals".text = ''
    [Icons]
    Theme=Papirus-Dark

    [KDE]
    widgetStyle=Breeze
  '';

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      { settings."org/gnome/desktop/interface".icon-theme = "Papirus-Dark"; }
    ];
  };

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.gnome.gnome-keyring.enable = true;

  xdg.mime.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };

  home-manager.users.gab = { config, ... }:
    let
      link = file: config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/nixos-config/home/desktop/umbriel/${file}";
    in
    {
      xdg.configFile."umbriel/config.toml".source = link "umbriel.toml";
      xdg.configFile."noctalia/config.toml".source = link "noctalia-settings.toml";
    };
}
