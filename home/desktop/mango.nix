{ config, ... }:
{
  xdg.configFile."mango/config.conf".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/nixos-config/home/desktop/mango/config.conf";
}
