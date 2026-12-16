{
  pkgs,
  ...
}:
{
  # SSDM(display manager)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "breeze";
  };

  environment.systemPackages = with pkgs; [
    # SDDMの壁紙の設定
    (writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      background="${../../../assets/flower.png}"
    '')
  ];
}
