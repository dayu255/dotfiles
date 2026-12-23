{
  ...
}:
{
  services.mako = {
    enable = true;
    settings = {
      font = "sans-serif 11";
      background-color = "#1f1f28b2";
      text-color = "#dcd7ba";
      border-color = "#957fb8";
      border-size = 1;
      border-radius = 5;
      progress-color = "over #957fb833";

      width = 360;
      height = 180;
      margin = 12;
      padding = "12,16";
      max-icon-size = 40;

      default-timeout = 5000;
      ignore-timeout = 1;

      "urgency=critical" = {
        border-color = "#e46876";
      };
    };
  };
}
