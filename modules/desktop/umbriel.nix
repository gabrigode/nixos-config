{ inputs, pkgs, lib, ... }:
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

  systemd.user.services.inir = {
    wantedBy = lib.mkForce [ "umbriel.service" ];
    partOf = lib.mkForce [ "umbriel.service" ];
    after = lib.mkForce [ "umbriel.service" ];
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
