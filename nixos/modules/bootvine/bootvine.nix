{ ... }:
{
  services.bootvine = {
    enable = true;
    settings = {
      timing.keep-final-frame-for = "500ms";
    };
  };
}
