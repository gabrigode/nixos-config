{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";  # troque pela sua versão, ou "nixos-unstable"
  };

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.pc = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [ ./hosts/nephtis/configuration.nix ];
    };
  };
}
