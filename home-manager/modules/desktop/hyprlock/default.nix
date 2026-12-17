{
  ...
}:
let
  fontFamily = "RedHatDisplay";
in
{
  programs.hyprlock = {
    enable = true;

    settings = {
      "$text" = "rgb(202, 211, 245)";

      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      animations = {
        enabled = true;
        bezier = [ "myBezier, 0.05, 0.9, 0.1, 1.05" ];
        animation = [
          "fadeIn, 1, 3, myBezier"
          "fadeOut, 1, 3, myBezier"
        ];
      };

      background = [
        {
          path = "screenshot";
          blur_passes = 2;
          blur_size = 7;
        }
      ];

      label = [
        {
          monitor = "";
          text = "$TIME";
          color = "$text";
          font_size = 90;
          # font_weight = 900;
          font_family = fontFamily;
          position = "-40, -10";
          halign = "right";
          valign = "top";
        }
        {
          monitor = "";
          text = "cmd[update:43200000] LANG=\"C\" date +\"%A, %B %d\"";
          color = "$text";
          font_size = 25;
          # font_weight = 600;
          font_family = fontFamily;
          position = "-40, -150";
          halign = "right";
          valign = "top";
        }
      ];

      input-field = [
        {
          size = "480, 80";
          position = "0, 0";
          halign = "center";
          valign = "center";
          monitor = "";
          dots_center = true;
          fade_on_empty = true;
          font_color = "rgb(202, 211, 245)";
          inner_color = "rgba(91, 96, 120, 0.4)";
          outer_color = "rgb(149, 127, 186)";
          outline_thickness = 4;
          placeholder_text = "";
          shadow_passes = 3;
          shadow_size = 3;
          fail_transition = 200;
        }
      ];
    };

  };
}
