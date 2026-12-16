{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cursorTheme = "WhiteSur-cursors";
in
{
  imports = [ inputs.silentSDDM.nixosModules.default ];

  options.programs.silentSDDM.theme = lib.mkOption {
    type = lib.types.enum [ "custom" ];
  };

  config.programs.silentSDDM = {
    enable = true;
    theme = "custom";
    package =
      inputs.silentSDDM.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
        (old: {
          src = pkgs.runCommand "silent-sddm-custom-source" { } ''
            mkdir -p "$out"
            cp -R ${old.src}/. "$out/"
            chmod u+w "$out/configs"
            install -m644 ${./custom.conf} "$out/configs/custom.conf"
          '';
        });
    backgrounds.flower = ../../../assets/flower.png;
    wayland = {
      enable = true;
      compositor = "kwin";
    };
  };

  config.services.displayManager.sddm.settings = {
    General.GreeterEnvironment = lib.mkForce (
      lib.concatStringsSep "," [
        "QML2_IMPORT_PATH=/run/current-system/sw/share/sddm/themes/silent/components/"
        "QT_IM_MODULE=qtvirtualkeyboard"
        "QT_WAYLAND_SHELL_INTEGRATION=layer-shell"
      ]
    );
    Theme = {
      CursorTheme = cursorTheme;
      CursorSize = 24;
    };
  };

  config.xdg.icons.fallbackCursorThemes = [ cursorTheme ];
  config.environment.systemPackages = [ pkgs.whitesur-cursors ];
}
