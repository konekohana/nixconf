{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    sable.url = "git+https://git.sable.moe/SableClient/sable-next?ref=refs/tags/latest";
  };

  outputs = {
    #self,
    nixpkgs,
    nixos-hardware,
    nixos-wsl,
    nix-darwin,
    home-manager,
    nix-index-database,
    sable,
    ...
  }: {
    nixosConfigurations = {
      peony = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit nixpkgs;
          inherit sable;
        };
        system = "x86_64-linux";
        modules = [
          hosts/peony
          modules/nixos/shell.nix
          modules/nixos/lix.nix
          nixos-hardware.nixosModules.framework-13-7040-amd
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.hana = hosts/peony/home;
            home-manager.users.root = {
              imports = [modules/home/shell.nix];
              home.username = "root";
              home.homeDirectory = "/root";
              home.stateVersion = "24.11";
            };
          }
        ];
      };

      baobab = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit nixpkgs;};
        system = "x86_64-linux";
        modules = [
          hosts/baobab
          modules/nixos/shell.nix
          modules/nixos/lix.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.hana = hosts/baobab/home;
            home-manager.users.root = {
              imports = [modules/home/shell.nix];
              home.username = "root";
              home.homeDirectory = "/root";
              home.stateVersion = "25.05";
            };
          }
        ];
      };

      basil = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit nixpkgs nix-index-database;};
        system = "x86_64-linux";
        modules = [
          nixos-wsl.nixosModules.default
          nix-index-database.nixosModules.default
          hosts/basil
          modules/nixos/shell.nix
          modules/nixos/lix.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.nixos = hosts/basil/home;
            home-manager.users.root = {
              imports = [modules/home/shell.nix];
              home.username = "root";
              home.homeDirectory = "/root";
              home.stateVersion = "26.05";
            };
          }
        ];
      };
    };

    darwinConfigurations = {
      malus = nix-darwin.lib.darwinSystem {
        specialArgs = {
          inherit nixpkgs nix-index-database;
          username = "hana.volkova";
        };
        modules = [
          nix-index-database.darwinModules.nix-index
          hosts/malus
          modules/nixos/lix.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = {username = "hana.volkova";};
            home-manager.users."hana.volkova" = hosts/malus/home;
          }
        ];
      };
    };
  };
}
