{
  ...
}:
let
  wallpaper = builtins.path {
    path = ../../../../assets + "/Päikesetõus_Paukjärve_vaatetornist.jpg";
    name = "wallpaper.jpg";
  };
in
{
  services.hyprpaper = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings = {
      splash = false;
      preload = [
        wallpaper
      ];
      wallpaper = [
        {
          monitor = "";
          path = wallpaper;
        }
      ];
    };
  };
}
