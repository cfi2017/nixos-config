{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  noctaliaCache = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  # These three displays are configured in portrait orientation in the Niri
  # profile. A horizontal workspace axis makes Umbriel's scrolling strip run
  # vertically on them; their windows then scroll up and down the screen.
  outputs = {
    "eDP-1" = {
      position = [
        0
        880
      ];
    };
    "Samsung Electric Company LC34G55T HNTYC01410" = {
      position = [
        1920
        880
      ];
      layout.scrolling.default_extent_fraction = 0.33333;
    };
    "Lenovo Group Limited Legion 27Q-10 UPACG819" = {
      scale = 0.8;
      transform = "270";
      position = [
        5360
        0
      ];
      workspace_axis = "horizontal";
      layout.scrolling.default_extent_fraction = 1.0;
    };
    "Lenovo Group Limited Legion 27Q-10 UPACC725" = {
      scale = 0.8;
      transform = "270";
      position = [
        3440
        0
      ];
      workspace_axis = "horizontal";
      layout.scrolling.default_extent_fraction = 1.0;
    };
    "PNP(AOC) U34G2G4R3 0x00000B3E" = {
      position = [
        0
        880
      ];
      layout.scrolling.default_extent_fraction = 0.33333;
    };
    "Samsung Electric Company LS24D60xU HNAY300293" = {
      mode = "2560x1440@59.951";
    };
    "Samsung Electric Company LS24A600U H4ZRB00204" = {
      mode = "2560x1440@59.951";
    };
    "Samsung Electric Company LS24A600U H4ZRC01370" = {
      transform = "90";
      position = [
        (-320)
        (-560)
      ];
      workspace_axis = "horizontal";
      layout.scrolling.default_extent_fraction = 1.0;
    };
    "Samsung Electric Company LS24A600U H4ZRC04399" = {
      position = [
        2240
        (-560)
      ];
    };
  };
in
{
  options.cfi2017.graphical.umbriel.enable =
    lib.mkEnableOption "Umbriel with the Noctalia desktop shell";

  config = lib.mkIf config.cfi2017.graphical.umbriel.enable {
    programs.umbriel.enable = true;

    # Umbriel and Noctalia publish matching binaries in this cache. Persist
    # these settings in the built system after the flake config is accepted.
    nix.settings = noctaliaCache;

    environment.systemPackages = with pkgs; [
      brightnessctl
      grim
      slurp
      wl-clipboard
    ];

    home-manager.users.${config.cfi2017.user.name} = {
      imports = [
        inputs.umbriel.homeModules.default
        inputs.noctalia.homeModules.default
      ];

      programs.umbriel = {
        enable = true;
        settings = {
          events = {
            lid_close = "umbriel msg output-disable eDP-1";
            lid_open = "umbriel msg output-enable eDP-1";
          };
          general.autostart = [ "noctalia" ];
          layout = {
            mode = "scrolling";
            gap = 8;
          };
          output = outputs;
          keybinds = {
            "Mod" = "spawn noctalia msg panel-toggle launcher";
            "Mod+Return" = "spawn kitty";
            "Mod+Q" = "window-close";
            "Mod+WheelUp" = "window-focus-up";
            "Mod+WheelDown" = "window-focus-down";
            "Mod+Shift+Escape" = "spawn noctalia msg panel-toggle session";
            "XF86AudioRaiseVolume" = {
              action = "spawn noctalia msg volume-up";
              allow_when_locked = true;
            };
            "XF86AudioLowerVolume" = {
              action = "spawn noctalia msg volume-down";
              allow_when_locked = true;
            };
            "XF86AudioMute" = {
              action = "spawn noctalia msg volume-mute";
              allow_when_locked = true;
              repeat = false;
            };
            "XF86MonBrightnessUp" = {
              action = "spawn noctalia msg brightness-up";
              allow_when_locked = true;
            };
            "XF86MonBrightnessDown" = {
              action = "spawn noctalia msg brightness-down";
              allow_when_locked = true;
            };
          };
        };
      };

      programs.noctalia = {
        enable = true;
        settings.theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Catppuccin";
        };
        settings.wallpaper = {
          enabled = true;
          default.path = "${./_assets/wallpaper-space-teal.png}";
        };
      };
    };
  };
}
