{
  inputs,
  pkgs,
  ...
}:
let
  # Home Managerと同じnixpkgs-unstableのHyprlandとportalを使う。
  pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  programs.hyprland = {
    enable = true;
    package = pkgs-unstable.hyprland;
    portalPackage = pkgs-unstable.xdg-desktop-portal-hyprland;
  };

  environment.systemPackages = [
    pkgs.kitty
  ];

  programs.dconf.enable = true;

  # USB Storage
  services.udisks2.enable = true;

  # PAM for hyprlock
  security.pam.services.hyprlock = { };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
    xdgOpenUsePortal = true;
    config = {
      # Hyprlandセッション用
      hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
      };
      # その他セッション（KDE等）用フォールバック
      common.default = [ "gtk" ];
    };
  };
}
