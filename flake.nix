{
  description = "I use nix, btw...!";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake/beta";
      inputs = {
        nixpkgs.follows = "nixpkgs-unstable";
        home-manager.follows = "home-manager";
      }; 
    };
    betterfox = {
      url = "github:yokoffing/Betterfox";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opencode.url = "github:dominicnunez/opencode-nix";
    nix-photogimp3 = {
      url = "github:3nol/nix-photogimp3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    artcraft = {
      url = "github:Ito-69/artcraft-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, ... }:
  let
    system = "x86_64-linux";
    unstable = inputs.nixpkgs-unstable.legacyPackages.${system};

    mkHost = hostName:
      nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit inputs hostName;
        };

        modules = [
          ./hosts/${hostName}/default.nix

          home-manager.nixosModules.home-manager

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;

              backupFileExtension = "backup";

              extraSpecialArgs = {
                inherit inputs unstable hostName;
              };

              users.shaaanuu = import ./home.nix;
            };
          }
        ];
      };
  in
  {
    nixosConfigurations = {
      toshiba = mkHost "toshiba";
      zephy = mkHost "zephy";
    };
  };
}
