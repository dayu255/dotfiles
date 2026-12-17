# ❄Dotfiles

My NixOS & home-manager configurations

![My Desktop ScreenShot](./assets/screenshot_20260811_045910.png "My Desktop ScreenShot")

| Category     | Name                 |
| ------------ | -------------------- |
| OS           | NixOS                |
| Shell        | zsh + Starship       |
| Terminal     | Kitty                |
| Editor       | Zed + Vim            |
| Browser      | Zen Browser          |
| WM           | Hyprland             |
| Status Bar   | Waybar               |
| App Launcher | Walker               |
| Font         | HackGen35 Console NF |

## 🚀Installation

### 🙇‍♀️Prerequisites

- nix-command
- flakes
- [nh](https://github.com/nix-community/nh) (Optional)

1. Clone this repository

   ```bash
   git clone git clone https://github.com/dayu255/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

1. Make `hardware-configuration.nix` for your host

   ```bash
   mkdir -p hosts/$HOST
   nixos-generate-config --show-hardware-config > hosts/$HOST/hardware-configuration.nix
   ```

1. Edit `flake.nix` to change your username

   ```nix
   let
     # === const variables ===
     system = "x86_64-linux";
     username = "dayu";         # Change Here!
     # =======================

     pkgs = nixpkgs-stable.legacyPackages.${system};

     pkgs-unstable = import nixpkgs-unstable {
       inherit system;
       config.allowUnfree = true;
     };
     in
   ```

1. Edit `flake.nix` to add profile for your host

   HOSTNAME is `echo $HOST`

   ```nix
   # Nixos
   nixosConfigurations = {
     shiratama = nixpkgs-stable.lib.nixosSystem {
       ...
     };

     # Add Here!
     HOSTNAME = nixpkgs-stable.lib.nixosSystem {
       inherit system;
       specialArgs = {
         inherit inputs;
         inherit username;
       };
       modules = [
         ./nixos
         ./hosts/HOSTNAME/hardware-configuration.nix

         # If you want to customize NixOS configuration
         #./hosts/HOSTNAME/configuration.nix
       ];
     };
   };

   # Home-Manager
   homeConfigurations = {
     "${username}@shiratama" = home-manager.lib.homeManagerConfiguration {
       ...
     };

     # Add Here!
     "${username}@HOSTNAME" = home-manager.lib.homeManagerConfiguration {
       pkgs = pkgs-unstable;
       extraSpecialArgs = {
         inherit inputs;
         inherit username;
       };
       modules = [
         ./home-manager

         # If you want to custumize home-manager configuration
         #./hosts/HOSTNAME/home.nix
       ];
     };
   };
   ```

1. Apply NixOS Configuration

   ```bash
   sudo nixos-rebuild switch --flake .
   ```

   If `nh` was installed,

   ```bash
   nh os switch .
   ```

1. Apply Home-Manager Configuration

   ```bash
   home-manager switch --flake .
   ```

   If `nh` was installed,

   ```bash
   nh home switch .
   ```

## CI

GitHub Actions runs on pull requests, pushes to `main`, and manual dispatches.
The workflow checks Nix formatting, evaluates every NixOS and standalone Home
Manager configuration, and builds the custom `qrun` and `nix-template` packages
(including the ShellCheck checks provided by `writeShellApplication`). Full system
and Home Manager closures are not built. CI uses `flake.lock` without updating it.

Run the same checks locally on `x86_64-linux`:

```bash
formatter="$(nix build --no-update-lock-file --no-link --print-out-paths .#formatter.x86_64-linux)"
git ls-files -z -- '*.nix' | xargs -0 -r "$formatter/bin/nixfmt" --check
nix flake check --no-update-lock-file --no-build --system x86_64-linux --show-trace
nix eval --no-update-lock-file --json --show-trace .#homeConfigurations \
  --apply 'builtins.mapAttrs (_: home: home.activationPackage.drvPath)'
nix build --no-update-lock-file --no-link --print-build-logs .#qrun .#nix-template
```

## 📁Directory Structure

```text
dotfiles
├── README.md
├── assets # Images
│   ├── cherry_blossom_night.jpeg
│   ├── flower.png
│   └── etc.
├── flake.nix # Entry point
├── flake.lock
├── hosts # Configurations for each host
│   ├── shiratama
│   │   ├── configuration.nix
│   │   ├── hardware-configuration.nix
│   │   └── home.nix
│   └── newhost
├── home-manager
│   ├── default.nix # Common Home-Manager configuration
│   └── modules # Reusable modules
│       ├── cli # CLI Tools
│       │   ├── git
│       │   │   └── default.nix
│       │   ├── starship
│       │   │   ├── default.nix
│       │   │   └── starship.toml
│       │   ├── vim
│       │   │   ├── default.nix
│       │   │   └── vimrc
│       │   ├── zsh
│       │   │     └── default.nix
│       │   └── etc.
│       ├── desktop # Desktop environment
│       │   ├── hypridle
│       │   │   └── default.nix
│       │   ├── hyprland
│       │   │   └── default.nix
│       │   ├── hyprpaper
│       │   │   └── default.nix
│       │   ├── plasma
│       │   │   └── default.nix
│       │   ├── walker
│       │   │   ├── config.toml
│       │   │   └── default.nix
│       │   ├── waybar
│       │   │   ├── config.jsonc
│       │   │   ├── reload.sh
│       │   │   ├── script
│       │   │   │   ├── docker-container.sh
│       │   │   │   ├── ip-info.sh
│       │   │   │   └── tailscale.sh
│       │   │   ├── style.css
│       │   │   └── default.nix
│       │   └── wlogout
│       │       └── default.nix
│       └── gui # GUI applications
│           ├── fcitx
│           │   ├── default.nix
│           │   └── profile
│           ├── kitty
│           │   └── default.nix
│           ├── ghostty
│           │   ├── config
│           │   └── default.nix
│           ├── wezterm
│           │   ├── wezterm.lua
│           │   └── default.nix
│           └── zed
│               └── default.nix
├── nixos
│   ├── default.nix # Common NixOS configuration
│   └── modules # Reusable modules
│       ├── bootvine
│       │   └── default.nix
│       ├── console
│       │   └── default.nix
│       ├── envfs
│       │   └── default.nix
│       ├── font
│       │   └── default.nix
│       ├── hyprland
│       │   └── default.nix
│       ├── nix-ld
│       │   └── default.nix
│       ├── nvidia
│       │   └── default.nix
│       ├── plasma
│       │   └── default.nix
│       ├── sddm
│       │   └── default.nix
│       └── tailscale
│           └── default.nix
└── pkgs # Home-made tools
  ├── nix-template
  │   ├── flake-template.nix
  │   ├── nix-template.nix
  │   └── nix-template.sh
  └── qrun
      ├── qrun.nix
      └── qrun.sh
```

## ©Credits & Assets

- /assets/cherry_blossom_night.jpeg: [Cherry blossoms along the moat of Hirosaki Castle at night 20260420h.jpg](https://commons.wikimedia.org/wiki/File:Cherry_blossoms_along_the_moat_of_Hirosaki_Castle_at_night_20260420h.jpg) by 掬茶, licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

- /assets/Helkivad_ööpilved_Kuresoo_kohal.jpg: [Helkivad ööpilved Kuresoo kohal.jpg](https://commons.wikimedia.org/wiki/File:Helkivad_%C3%B6%C3%B6pilved_Kuresoo_kohal.jpg) by Martin Koitmäe, licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.en).

- /assets/Päikesetõus_Paukjärve_vaatetornist.jpg: [Päikesetõus Paukjärve vaatetornist.jpg](https://commons.wikimedia.org/wiki/File:P%C3%A4ikeset%C3%B5us_Paukj%C3%A4rve_vaatetornist.jpg) by Tõnis Tuuder, licensed by [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/deed.en).
