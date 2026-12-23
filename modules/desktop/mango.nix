{ ... }:
{
  imports = [ ./dms.nix ];

  programs.mango.enable = true;

  home-manager.users.gab.imports = [ ../../home/desktop/mango.nix ];
}
