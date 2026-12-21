{ inputs, pkgs, ... }:
{
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.inir.nixosModules.default
  ];

  programs.umbriel.enable = true;
  programs.xwayland.enable = true;
  
  programs.inir = {
    enable = true;
    users = [ "gab" ];
    desktop.enable = false;
  };

  # The iNiR NixOS module only hooks its shell to niri.service; start it in Umbriel sessions too.
  systemd.user.services.inir = {
    wantedBy = [ "umbriel.service" ];
    partOf = [ "umbriel.service" ];
    after = [ "umbriel.service" ];
  };
  
  #To enable Noctalia 
  
  #environment.systemPackages = [
  #  inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
  #];
  
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };
}
