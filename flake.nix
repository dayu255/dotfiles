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
      url = "github:aster-void/nix-meltype";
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
      # === const variables ===
      system = "x86_64-linux";
      username = "dayu";
      # =======================

      # pkgs for formatter
      pkgs = nixpkgs-stable.legacyPackages.${system};

      # nixpkgs-unstableをallowUnfreeにしたインスタンス
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs-unstable.lib.genAttrs systems;
    in
    {
      # Format Style
      formatter.${system} = pkgs.nixfmt;

      # Nixos
      nixosConfigurations = {
        # nixpkgs-stableを渡す
        shiratama = nixpkgs-stable.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            inherit username;
          };
          modules = [
            ./nixos/default.nix
            ./hosts/shiratama/configuration.nix
            ./hosts/shiratama/hardware-configuration.nix
            bootvine.nixosModules.default
          ];
        };
      };

      # Home-Manager
      homeConfigurations = {
        "${username}@shiratama" = home-manager.lib.homeManagerConfiguration {
          # nixpkgs-unstableを渡す
          pkgs = pkgs-unstable;
          extraSpecialArgs = {
            inherit system;
            inherit inputs;
            inherit username;
          };
          modules = [
            ./home-manager/default.nix
            ./hosts/shiratama/home.nix
            plasma-manager.homeModules.plasma-manager
            inputs.walker.homeManagerModules.default
            inputs.codex-desktop-linux.homeManagerModules.default
            inputs.nix-meltype.homeModules.default
          ];
        };
      };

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
