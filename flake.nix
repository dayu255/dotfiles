{
  inputs = {
    # Stable nixpkgs
    nixpkgs-stable = {
      url = "github:NixOS/nixpkgs/nixos-26.11";
    };

    # Unstable nixpkgs
    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

    # Home-Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Plasma-Manager
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.home-manager.follows = "home-manager";
    };

    # Walker
    walker = {
      url = "github:abenz1267/walker";
    };

    # Zen-Browser
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Hazkey
    nix-hazkey = {
      url = "github:aster-void/nix-hazkey";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nix-meltype = {
      url = "github:dayu255/nix-meltype";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    codex-desktop-linux = {
      url = "github:ilysenko/codex-desktop-linux";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
  };

  outputs =
    {
      self,
      nixpkgs-stable,
      nixpkgs-unstable,
      home-manager,
      plasma-manager,
      walker,
      zen-browser,
      helium,
      nix-hazkey,
      codex-desktop-linux,
      bootvine,
      ...
    }@inputs:
    let
      inherit (nixpkgs-unstable) lib;

      # === const variables ===
      username = "dayu";
      hostSystems = {
        shiratama = "x86_64-linux";
      };
      # =======================

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;
    in
    {
      # Format Style
      formatter = forAllSystems (system: nixpkgs-stable.legacyPackages.${system}.nixfmt);

      # Nixos
      nixosConfigurations = lib.mapAttrs (
        hostName: system:
        nixpkgs-stable.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs username;
          };
          modules = [
            ./nixos
            ./hosts/${hostName}/configuration.nix
            ./hosts/${hostName}/hardware-configuration.nix
            bootvine.nixosModules.default
          ];
        }
      ) hostSystems;

      # Home-Manager
      homeConfigurations = lib.mapAttrs' (
        hostName: system:
        lib.nameValuePair "${username}@${hostName}" (
          home-manager.lib.homeManagerConfiguration {
            pkgs = import nixpkgs-unstable {
              inherit system;
              config.allowUnfree = true;
            };
            extraSpecialArgs = {
              inherit system inputs username;
            };
            modules = [
              ./home-manager
              ./hosts/${hostName}/home.nix
              plasma-manager.homeModules.plasma-manager
              inputs.walker.homeManagerModules.default
              inputs.codex-desktop-linux.homeManagerModules.default
              inputs.nix-meltype.homeModules.default
            ];
          }
        )
      ) hostSystems;

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs-unstable.legacyPackages.${system};
        in
        {
          nix-template = pkgs.callPackage ./pkgs/nix-template/nix-template.nix { };
          qrun = pkgs.callPackage ./pkgs/qrun/qrun.nix { };
        }
      );
    };

}
