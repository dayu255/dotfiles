{ ... }:
let
  kanagawa = {
    base00 = "1F1F28"; # sumiInk3
    base01 = "2A2A37"; # sumiInk4
    base02 = "363646"; # sumiInk5
    base03 = "727169"; # fujiGray
    base04 = "C8C093"; # oldWhite
    base05 = "DCD7BA"; # fujiWhite
    base06 = "DCD7BA";
    base07 = "DCD7BA";
    base08 = "E46876"; # waveRed
    base09 = "FFA066"; # surimiOrange
    base0A = "E6C384"; # carpYellow
    base0B = "98BB6C"; # springGreen
    base0C = "7AA89F"; # waveAqua2
    base0D = "7E9CD8"; # crystalBlue
    base0E = "957FB8"; # oniViolet
    base0F = "D27E99"; # sakuraPink
  };
in
{
  services.bootvine = {
    enable = true;
    theme = kanagawa;
    settings = {
      palette.running = "base0A";
      console-palette = {
        background = "black";
        emphasis = "white";
        muted = "gray";
        dim = "dark-gray";
        line = "dark-gray";
        running = "yellow";
        done = "green";
        failed = "light-red";
        waiting = "blue";
        info = "blue";
        accent = "cyan";
        highlight = "magenta";
      };
      timing.keep-final-frame-for = "500ms";
    };
  };

  console = {
    earlySetup = true;
    colors = with kanagawa; [
      base00 # black
      base08 # red
      base0B # green
      base0A # yellow
      base0D # blue
      base0E # magenta
      base0C # cyan
      base04 # gray
      base03 # dark-gray
      base08 # light-red
      base0B # light-green
      base0A # light-yellow
      base0D # light-blue
      base0E # light-magenta
      base0C # light-cyan
      base05 # white
    ];
  };
}
