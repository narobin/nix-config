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
    stalwart-pr = {
      url = "github:NixOS/nixpkgs/pull/552103/head";
      flake = false;
    };
    nixvim.url = "github:nix-community/nixvim";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    devenv.url = "github:cachix/devenv";
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      sops-nix,
      stalwart-pr,
      nixvim,
      disko,
      ...
    }@inputs:
    let
      homeManagerCommon = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        overwriteBackup = true;
        extraSpecialArgs = { inherit inputs; };
        sharedModules = [
          (_: {
            home.stateVersion = "26.05";
            programs.home-manager.enable = true;
          })
          nixvim.homeModules.nixvim
          ./modules/home
        ];
      };
      devenvCommon = {
        nix.settings = {
          extra-substituters = [
            "https://devenv.cachix.org"
            "https://cachix.cachix.org"
          ];
          extra-trusted-public-keys = [
            "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
            "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
          ];
        };
      };
      mkDarwinHost =
        name: module:
        nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            (_: { my.hostName = name; })
            home-manager.darwinModules.home-manager
            { home-manager = homeManagerCommon; }
            devenvCommon
            sops-nix.darwinModules.sops
            ./hardware/darwin
            ./modules/shared
            ./modules/darwin
            ./users
            ./hosts
            module
          ];
        };
      mkHost =
        name: module:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            (_: { my.hostName = name; })
            home-manager.nixosModules.home-manager
            {
              home-manager = homeManagerCommon;
              disabledModules = [ "services/mail/stalwart.nix" ];
              # TODO: turn back on once stalwart PR merged
              documentation.doc.enable = false;
            }
            devenvCommon
            disko.nixosModules.disko
            "${stalwart-pr}/nixos/modules/services/mail/stalwart"
            "${stalwart-pr}/nixos/modules/services/mail/stalwart/provision.nix"
            sops-nix.nixosModules.sops
            ./modules/shared
            ./modules/nixos
            ./users
            ./hosts
            module
          ];
        };
    in
    {
      nixosConfigurations = {
        # servitor = mkHost "servitor" ./hosts/servitor;
        vrrr = mkHost "vrrr" ./hosts/vrrr.nix;
        astropath = mkHost "astropath" ./hosts/astropath.nix;
      };

      darwinConfigurations = {
        throne-console = mkDarwinHost "throne-console" ./hosts/throne-console.nix;
        codifier = mkDarwinHost "codifier" ./hosts/codifier.nix;
      };
    };
}
