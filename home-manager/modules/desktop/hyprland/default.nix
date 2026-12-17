{
  config,
  pkgs,
  lib,
  ...
}:
let
  lua = lib.generators.mkLuaInline;

  dsp = {
    #exec = cmd: lua ''hl.dsp.exec_cmd("${cmd}")'';
    exec = cmd: lua "hl.dsp.exec_cmd([[${cmd}]])";
    close = lua "hl.dsp.window.close()";
    exit = lua "hl.dsp.exit()";
    float = lua ''hl.dsp.window.float({ action = "toggle" })'';
    fullscreen = lua ''hl.dsp.window.fullscreen_state({ internal = 2, client = 0, action = "toggle" })'';
    pseudo = lua "hl.dsp.window.pseudo()";
    layout = msg: lua ''hl.dsp.layout("${msg}")'';
    focus = dir: lua ''hl.dsp.focus({ direction = "${dir}" })'';
    swap = dir: lua ''hl.dsp.window.swap({ direction = "${dir}" })'';
    moveDir = dir: lua ''hl.dsp.window.move({ direction = "${dir}" })'';
    toggleSpecial = name: lua ''hl.dsp.workspace.toggle_special("${name}")'';
    moveToSpecial = name: lua ''hl.dsp.window.move({ workspace = "special:${name}" })'';
    focusWorkspace = ws: lua ''hl.dsp.focus({ workspace = "${toString ws}" })'';
    moveToWorkspace = ws: lua ''hl.dsp.window.move({ workspace = "${toString ws}" })'';
    moveToMonitor = dir: lua ''hl.dsp.window.move({ monitor = "${dir}" })'';
    focusMonitor = dir: lua ''hl.dsp.focus({ monitor = "${dir}" })'';
    drag = lua "hl.dsp.window.drag()";
    resize = lua "hl.dsp.window.resize()";
    sendshortcut = mod: key: lua ''hl.dsp.send_shortcut({ mods = "${mod}", key = "${key}" })'';
  };

  bind = keys: dispatcher: {
    _args = [
      keys
      dispatcher
    ];
  };
  bindOpts = keys: dispatcher: opts: {
    _args = [
      keys
      dispatcher
      opts
    ];
  };

  workspaceBinds = lib.concatMap (
    i:
    let
      key = toString (lib.mod i 10);
    in
    [
      (bind "SUPER + ${key}" (dsp.focusWorkspace i))
      (bind "SUPER + SHIFT + ${key}" (dsp.moveToWorkspace i))
    ]
  ) (lib.range 1 10);

  startupScript = pkgs.writeShellScriptBin "start" ''
    ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent &
    ${pkgs.waybar}/bin/waybar &
    nm-applet --indicator &
  '';
in
{
  services.udiskie = {
    enable = true;
    automount = true;
    settings.program_options.file_manager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
  };

  home.pointerCursor = {
    enable = true;
    package = pkgs.whitesur-cursors;
    name = "WhiteSur-cursors";
    size = 24;
  };

  # Dependency====================
  home.packages = with pkgs; [
    # Filer
    kdePackages.dolphin

    # Clip-Board
    wl-clipboard

    # Image Viewer
    swayimg

    # Screen Shot
    grimblast
    satty
    wf-recorder
    slurp

    # Certification Agent
    hyprpolkitagent

    # Control brightness CLI
    brightnessctl

    # Network GUI
    networkmanagerapplet

    # Audio GUI
    pwvucontrol

    # Bluetooth GUI
    overskride

    # Monitor Mirror
    wl-mirror

    # Color Picker
    hyprpicker

    # Desktop Portal
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/jpeg" = "swayimg.desktop";
      "image/png" = "swayimg.desktop";
      "image/gif" = "swayimg.desktop";
      "image/webp" = "swayimg.desktop";
      "image/bmp" = "swayimg.desktop";
    };
  };

  imports = [
    ../waybar
    ../wlogout
    ../hyprpaper
    ../hypridle
    ../hyprlock
    ../walker
    ../mako
  ];
  # ==============================

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    settings = {
      monitor = [
        {
          output = "eDP-1";
          mode = "preferred";
          position = "auto";
          scale = "1.25";
        }
        {
          output = "HDMI-A-1";
          mode = "highrr";
          position = "auto";
          scale = "1";
        }
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = "1";
        }
      ];

      config = {
        general = {
          gaps_in = 4;
          gaps_out = 6;
          border_size = 2;
          col = {
            active_border = "rgb(957fb8)";
            inactive_border = "rgb(2a2a37)";
          };
        };

        decoration = {
          rounding = 5;
          active_opacity = 1.00;
          # inactive_opacity = 0.925;

          dim_inactive = true;
          dim_strength = 0.1;
          shadow = {
            enabled = true;
            range = 15;
            render_power = 3;
            color = "rgba(00000055)";
          };

          blur = {
            enabled = true;
            size = 3;
            passes = 1;
            vibrancy = 0.1696;
          };
        };

        animations = {
          enabled = true;
        };

        dwindle = {
          force_split = 2;
          preserve_split = true;
        };

        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          force_default_wallpaper = 0;
        };

        input = {
          kb_layout = "jp";
          follow_mouse = 0;
          sensitivity = -0.2;
          natural_scroll = false;
          touchpad = {
            natural_scroll = true;
          };
        };

        render = {
          cm_auto_hdr = 0;
        };

        xwayland = {
          force_zero_scaling = true;
        };

        cursor.enable_hyprcursor = false;

        debug = {
          disable_logs = false;
        };
      };

      env = [
        {
          _args = [
            "LANG"
            "ja_JP.UTF-8"
          ];
        }
        {
          _args = [
            "XCURSOR_THEME"
            config.home.pointerCursor.name
          ];
        }
        {
          _args = [
            "XCURSOR_SIZE"
            (toString config.home.pointerCursor.size)
          ];
        }
      ];

      curve = [
        {
          _args = [
            "myBezier"
            {
              type = "bezier";
              points = lua "{ {0.05, 0.9}, {0.1, 1.05} }";
            }
          ];
        }
        {
          _args = [
            "overshot"
            {
              type = "bezier";
              points = lua "{ {0.25, 0.9}, {0.1, 1.1} }";
            }
          ];
        }
        {
          _args = [
            "rubber"
            {
              type = "spring";
              mass = 1;
              stiffness = 70;
              dampening = 10;
            }
          ];
        }
      ];

      animation = [
        {
          leaf = "windows";
          enabled = true;
          speed = 5;
          bezier = "myBezier";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 7;
          bezier = "default";
          style = "popin 80%";
        }
        {
          leaf = "border";
          enabled = true;
          speed = 10;
          bezier = "default";
        }
        {
          leaf = "borderangle";
          enabled = true;
          speed = 8;
          bezier = "default";
        }
        {
          leaf = "fade";
          enabled = true;
          speed = 7;
          bezier = "default";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 6;
          bezier = "default";
        }
      ];

      window_rule = [
        # Kitty の最大化要求を無視して、通常のタイル配置を維持する
        {
          match = {
            class = "^kitty$";
          };
          suppress_event = "maximize";
        }

        # Network Manager Applet
        {
          match = {
            class = "^nm-applet$";
          };
          float = true;
        }
        {
          match = {
            class = "^nm-connection-editor$";
          };
          float = true;
        }

        # pwvucontrol(Audio GUI)
        {
          match = {
            class = "^com.saivert.pwvucontrol$";
          };
          float = true;
        }

        # overskride(Bluetooth GUI)
        {
          match = {
            class = "^io.github.kaii_lb.Overskride$";
          };
          float = true;
          # size = [ "50%" "50%" ];
          size = [
            1000
            800
          ];
        }

        # Picture in Picture
        {
          match = {
            #class = "^zen$";
            title = "^ピクチャーインピクチャー$";
          };
          float = true;
          pin = true;
          size = [
            480
            270
          ];
          opacity = "1.0 0.5";
          no_blur = true;
          decorate = false;
          center = false;
          move = [
            "(monitor_w-window_w-30)"
            "65"
          ];
        }

        # Zen Browser
        {
          match = {
            class = "^zen$";
            initial_title = "^Zen Browser$";
          };
        }
      ];

      on = {
        _args = [
          "hyprland.start"
          (lua ''
            function()
              hl.exec_cmd("${startupScript}/bin/start")
            end'')
        ];
      };

      bind = [
        # App launchers
        (bind "SUPER + B" (dsp.exec "zen"))
        (bind "SUPER + K" (dsp.exec "kitty"))
        (bind "SUPER + Z" (dsp.exec "zeditor"))
        (bind "SUPER + E" (dsp.exec "dolphin"))
        (bind "SUPER + SPACE" (dsp.exec "walker"))
        (bind "SUPER + CTRL + V" (dsp.exec "walker -m clipboard"))
        (bind "SUPER + M" (dsp.exec "kitty nvim ~/Cortex/00_NOTES/temp.md"))

        # Screenshots image
        (bind "SUPER + CTRL + 4" (
          dsp.exec "grimblast --freeze save area - | satty --filename - --fullscreen --output-filename ~/Pictures/$(date '+%Y-%m-%d_%H:%M:%S').png"
        ))
        # Screenshots movie
        (bind "SUPER + CTRL + 5" (
          dsp.exec "wf-recorder -g \"$(slurp)\" -f ~/Videos/record_$(date +%Y%m%d_%H%M%S).mp4"
        ))
        # Stop screenshots movie
        (bind "SUPER + CTRL + 6" (dsp.exec "pkill -SIGINT wf-recorder"))

        # Universal copy/paste
        (bind "SUPER + C" (dsp.sendshortcut "CTRL" "Insert"))
        (bind "SUPER + V" (dsp.sendshortcut "SHIFT" "Insert"))
        (bind "SUPER + X" (dsp.sendshortcut "CTRL" "X"))

        # Window management
        (bind "SUPER + Q" dsp.close)
        # (bind "SUPER + SHIFT + Q" dsp.exit)
        (bind "SUPER + CTRL + Q" (dsp.exec "wlogout -m 400"))
        (bind "SUPER + L" (dsp.exec "hyprlock"))
        (bind "SUPER + T" dsp.float)
        (bind "SUPER + F" dsp.fullscreen)
        (bind "SUPER + P" dsp.pseudo)
        (bind "SUPER + J" (dsp.layout "togglesplit"))

        # Focus
        (bind "SUPER + left" (dsp.focus "left"))
        (bind "SUPER + right" (dsp.focus "right"))
        (bind "SUPER + up" (dsp.focus "up"))
        (bind "SUPER + down" (dsp.focus "down"))

        # Swap windows
        (bind "SUPER + SHIFT + left" (dsp.swap "left"))
        (bind "SUPER + SHIFT + right" (dsp.swap "right"))
        (bind "SUPER + SHIFT + up" (dsp.swap "up"))
        (bind "SUPER + SHIFT + down" (dsp.swap "down"))

        # Move windows(ウィンドウ自体の移動)
        (bind "SUPER + CTRL + left" (dsp.moveDir "l"))
        (bind "SUPER + CTRL + right" (dsp.moveDir "r"))
        (bind "SUPER + CTRL + up" (dsp.moveDir "u"))
        (bind "SUPER + CTRL + down" (dsp.moveDir "d"))

        # Special workspace
        (bind "SUPER + S" (dsp.toggleSpecial "magic"))
        (bind "SUPER + SHIFT + S" (dsp.moveToSpecial "magic"))
        (bind "SUPER + CTRL + S" (dsp.moveToWorkspace "e+0"))

        # Scroll through workspaces
        (bind "SUPER + mouse_down" (dsp.focusWorkspace "e+1"))
        (bind "SUPER + mouse_up" (dsp.focusWorkspace "e-1"))

        # Volume keys
        (bindOpts "XF86AudioRaiseVolume" (dsp.exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 5%+")
          {
            locked = true;
            repeating = true;
          }
        )
        (bindOpts "XF86AudioLowerVolume" (dsp.exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") {
          locked = true;
          repeating = true;
        })
        (bindOpts "XF86AudioMute" (dsp.exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") {
          locked = true;
        })
        (bindOpts "XF86AudioMicMute" (dsp.exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") {
          locked = true;
        })

        # Brightness keys
        (bindOpts "XF86MonBrightnessUp" (dsp.exec "brightnessctl -d intel_backlight set 5%+") {
          locked = true;
          repeating = true;
        })
        (bindOpts "XF86MonBrightnessDown" (dsp.exec "brightnessctl -d intel_backlight set 5%-") {
          locked = true;
          repeating = true;
        })

        # Lib close
        (bindOpts "switch:on:Lid Switch" (dsp.exec "${pkgs.systemd}/bin/systemctl suspend") {
          locked = true;
        })

        # Mouse move/resize
        (bindOpts "SUPER + mouse:272" dsp.drag { mouse = true; })
        (bindOpts "SUPER + mouse:273" dsp.resize { mouse = true; })

        # Move window between monitors
        (bind "SUPER + ALT + left" (dsp.moveToMonitor "l"))
        (bind "SUPER + ALT + right" (dsp.moveToMonitor "r"))
        (bind "SUPER + ALT + up" (dsp.moveToMonitor "u"))
        (bind "SUPER + ALT + down" (dsp.moveToMonitor "d"))
      ]
      ++ workspaceBinds;

      gesture = [
        {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        }
      ];
    };
  };
}
