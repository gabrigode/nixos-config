{ inputs, pkgs, ... }:
{
  imports = [
    ./dms.nix
    ./skwd-wall.nix
  ];

  programs.mango.enable = true;

  home-manager.users.gab.imports = [ ../../home/desktop/mango.nix ];
}
