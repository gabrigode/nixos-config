{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    xlibre-overlay.url = "git+https://codeberg.org/takagemacoed/xlibre-overlay?ref=dev";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    skwd-wall = {
      url = "github:liixini/skwd-wall/nix";
       inputs.nixpkgs.follows = "nixpkgs";
    };

    recomplauncher = {
      url = "github:elripalda/RecompLauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Arc-Horizon GTK + Papirus-Horizon icons (packages/horizon-themes)
    horizon-dotfiles = { url = "github:drahenprofi/dotfiles/5530ed17ebebba91d7b3b4e2bbfec54839ebd03f"; flake = false; };
  };

  outputs = inputs@{ nixpkgs, ... }:
    let
      system = "x86_64-linux";

      mkHost = { host, desktop, extraDesktops ? [ ] }:
        let
          baseModules = [
            host
            ./modules/home-manager.nix
            ./modules/desktop/profile-isolation.nix
          ];
          desktopModule = name: ./modules/desktop/${name}.nix;
          tag = name: { desktop.profile = name; };
        in
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = baseModules ++ [
            (desktopModule desktop)
            (tag desktop)
            {
              specialisation = nixpkgs.lib.genAttrs extraDesktops (name: {
                inheritParentConfig = false;
                configuration.imports = baseModules ++ [ (desktopModule name) (tag name) ];
              });
            }
          ];
        };
    in {
      nixosConfigurations = {
        nephtis = mkHost {
          host = ./hosts/nephtis/configuration.nix;
          desktop = "umbriel";
          extraDesktops = [ "gnome" "cinnamon" "kde" "xfce" ];
        };
        t14 = mkHost {
          host = ./hosts/t14/configuration.nix;
          desktop = "cinnamon";
          extraDesktops = [ "gnome" ];
        };
      };
    };
}
