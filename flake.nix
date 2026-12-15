{
  description = "nix config for Nazh and Cabine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      sops-nix,
      ...
    }@inputs:
    let
      mkDarwinHost =
        module:
        nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs; };
                sharedModules = [
                  (_: {
                    home.stateVersion = "26.05";
                    programs.home-manager.enable = true;
                  })
                ];
              };
            }
            sops-nix.darwinModules.sops
            ./modules/shared
            ./modules/darwin
            ./users
            module
          ];
        };
      mkHost =
        module:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs; };
                sharedModules = [
                  (_: {
                    home.stateVersion = "26.05";
                    programs.home-manager.enable = true;
                  })
                ];
              };
            }
            sops-nix.nixosModules.sops
            ./modules/shared
            ./modules/nixos
            ./users
            module
          ];
        };
    in
    {
      nixosConfigurations = {
        # servitor = mkHost ./hosts/servitor;
        vrrr = mkHost ./hosts/vrrr;
      };

      darwinConfigurations = {
        throne-console = mkDarwinHost ./hosts/throne-console;
        codifier = mkDarwinHost ./hosts/codifier;
      };
    };
}
