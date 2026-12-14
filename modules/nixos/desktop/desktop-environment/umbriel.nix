{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  kitty-cwd = import ./kitty-cwd.nix { inherit pkgs; };
  displayState = import ./display-state.nix { inherit pkgs; };

  lidClose = pkgs.writeShellApplication {
    name = "umbriel-lid-close";
    runtimeInputs = [
      displayState
      config.programs.umbriel.package
    ];
    text = ''
      # Match logind's docked rule: an external display means stay awake and
      # remove the internal panel; otherwise leave it alone so lid-close can
      # suspend the laptop.
      if display-state external-connected; then
        umbriel msg output-disable eDP-1
      fi
    '';
  };

  noctaliaCache = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  librepods = pkgs.stdenv.mkDerivation {
    pname = "librepods-noctalia";
    version = "unstable";
    src = inputs.librepods;
    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
      qt6.wrapQtAppsHook
    ];
    buildInputs = with pkgs; [
      libpulseaudio
      openssl
      qt6.qtbase
      qt6.qtconnectivity
      qt6.qtdeclarative
      qt6.qttools
    ];
    cmakeFlags = [ "-DBUILD_TESTING=OFF" ];
  };

  lyricsPython = pkgs.python3.withPackages (pythonPackages: [
    pythonPackages.syncedlyrics
  ]);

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
    };
    "Lenovo Group Limited Legion 27Q-10 UPACC725" = {
      scale = 0.8;
      transform = "270";
      position = [
        3440
        0
      ];
      workspace_axis = "horizontal";
    };
    "AOC U34G2G4R3 0x00000B3E" = {
      position = [
        0
        880
      ];
      layout.scrolling.default_extent_fraction = 0.33333;
    };
    "Samsung Electric Company LS24D60xU HNAY300293" = {
      mode = "2560x1440@59.951";
      position = [
        4480
        880
      ];
      layout.scrolling.default_extent_fraction = 0.5;
    };
    "Samsung Electric Company LS24A600U H4ZRB00204" = {
      mode = "2560x1440@59.951";
      position = [
        1920
        880
      ];
      layout.scrolling.default_extent_fraction = 0.5;
    };
    "Samsung Electric Company LS24A600U H4ZRC01370" = {
      transform = "90";
      position = [
        (-320)
        (-560)
      ];
      workspace_axis = "horizontal";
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
      coreutils
      gtk3
      libnotify
      playerctl
      procps
      lyricsPython
      wl-clipboard
    ];

    home-manager.users.${config.cfi2017.user.name} = {
      imports = [
        inputs.umbriel.homeModules.default
        inputs.noctalia.homeModules.default
      ];

      home.packages = [
        librepods
        pkgs.spotify-player
      ];

      systemd.user.services.librepods = {
        Unit = {
          Description = "AirPods support for the Noctalia shell";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${librepods}/bin/librepods --headless";
          Restart = "on-failure";
          RestartSec = 5;
          Environment = [ "QT_LOGGING_RULES=openpods.debug=false" ];
          UMask = "0077";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };

      systemd.user.services.noctalia-spotify-lyrics = {
        Unit = {
          Description = "Noctalia Spotify lyrics daemon";
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${lyricsPython}/bin/python3 ${inputs.noctalia-community-plugins}/spotify-lyrics/spotify_lyrics_daemon.py";
          Restart = "always";
          RestartSec = 3;
        };
        Install.WantedBy = [ "default.target" ];
      };

      programs.umbriel = {
        enable = true;
        settings = {
          include.optional.files = [ "noctalia-shaders.toml" ];
          events = {
            lid_close = lib.getExe lidClose;
            lid_open = "umbriel msg output-enable eDP-1";
          };
          general.autostart = [ "noctalia" ];
          layout = {
            mode = "scrolling";
            gap = 8;
            extent_presets = [
              0.333
              0.5
              0.667
            ];
          };
          input.touchpad.natural_scroll = false;
          input.mouse.sensitivity = -0.2;
          output = outputs;
          keybinds = {
            # The launcher is on Mod+D; the other shortcuts map Niri actions
            # onto Umbriel equivalents.
            "Mod+Return" = "spawn kitty";
            "Mod+Shift+Return" = "spawn ${kitty-cwd}";
            "Mod+D" = "spawn noctalia msg panel-toggle launcher";
            "Mod+F1" = "cheatsheet-toggle";
            "Mod+Shift+Q" = "window-close";

            "Mod+H" = "window-focus-left";
            "Mod+L" = "window-focus-right";
            "Mod+J" = "window-focus-down";
            "Mod+K" = "window-focus-up";

            "Mod+Shift+H" = "column-move-left";
            "Mod+Shift+L" = "column-move-right";
            "Mod+Shift+J" = "window-move-down";
            "Mod+Shift+K" = "window-move-up";
            "Mod+Comma" = "window-consume-from-right";
            "Mod+Period" = "window-move-right";

            "Mod+Ctrl+Left" = "output-focus-left";
            "Mod+Ctrl+Down" = "output-focus-down";
            "Mod+Ctrl+Up" = "output-focus-up";
            "Mod+Ctrl+Right" = "output-focus-right";
            "Mod+Shift+Ctrl+Left" = "column-move-to-output-left";
            "Mod+Shift+Ctrl+Down" = "column-move-to-output-down";
            "Mod+Shift+Ctrl+Up" = "column-move-to-output-up";
            "Mod+Shift+Ctrl+Right" = "column-move-to-output-right";

            "Mod+Page_Down" = "workspace-next";
            "Mod+Page_Up" = "workspace-previous";
            "Mod+U" = "workspace-next";
            "Mod+I" = "workspace-previous";
            "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
            "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
            "Mod+Ctrl+U" = "column-move-to-workspace-next";
            "Mod+Ctrl+I" = "column-move-to-workspace-previous";

            "Mod+1" = "workspace-switch --index 1";
            "Mod+2" = "workspace-switch --index 2";
            "Mod+3" = "workspace-switch --index 3";
            "Mod+4" = "workspace-switch --index 4";
            "Mod+5" = "workspace-switch --index 5";
            "Mod+6" = "workspace-switch --index 6";
            "Mod+7" = "workspace-switch --index 7";
            "Mod+8" = "workspace-switch --index 8";
            "Mod+9" = "workspace-switch --index 9";
            "Mod+Shift+1" = "column-move-to-workspace --index 1";
            "Mod+Shift+2" = "column-move-to-workspace --index 2";
            "Mod+Shift+3" = "column-move-to-workspace --index 3";
            "Mod+Shift+4" = "column-move-to-workspace --index 4";
            "Mod+Shift+5" = "column-move-to-workspace --index 5";
            "Mod+Shift+6" = "column-move-to-workspace --index 6";
            "Mod+Shift+7" = "column-move-to-workspace --index 7";
            "Mod+Shift+8" = "column-move-to-workspace --index 8";
            "Mod+Shift+9" = "column-move-to-workspace --index 9";

            "Mod+V" = "window-toggle-floating";
            "Mod+F" = "window-toggle-maximize";
            "Mod+Shift+F" = "window-toggle-fullscreen";
            "Mod+R" = "window-cycle-primary-extent";
            "Mod+Ctrl+H" = "window-modify-primary-extent -0.1";
            "Mod+Ctrl+L" = "window-modify-primary-extent 0.1";
            "Mod+Ctrl+K" = "window-modify-secondary-extent -0.1";
            "Mod+Ctrl+J" = "window-modify-secondary-extent 0.1";

            "Mod+Alt+L" = "spawn noctalia msg session lock";
            "Mod+Alt+E" = "spawn kitty --hold -e yazi";
            "Mod+Alt+N" = "spawn noctalia msg panel-toggle notifications";
            "Mod+Alt+V" = "spawn noctalia msg panel-toggle clipboard";

            "Print" = "spawn noctalia msg screenshot-region";
            "Ctrl+Print" = "spawn noctalia msg screenshot-fullscreen";
            "Alt+Print" = "spawn noctalia msg screenshot-window";

            "Mod+WheelUp" = "window-focus-up";
            "Mod+WheelDown" = "window-focus-down";
            "Mod+Shift+Escape" = "spawn noctalia msg panel-toggle session";
            "Mod+Shift+E" = "session-quit skip-confirmation";
            "Mod+Shift+P" = "dpms-off";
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
        settings.shell = {
          clipboard_enabled = true;
          screenshot = {
            save_to_file = true;
            directory = "~/pictures/screenshots";
            filename_pattern = "screenshot-%Y-%m-%d-%H-%M-%S";
            append_mode_suffix = false;
            annotate = true;
          };
        };
        settings.plugins.enabled = [
          "harveywuk/airpods"
          "prponkshe/umbriel-displays"
          "noctalia/umbriel-companion"
          "andrewdems/vpn-manager"
          "barrulus/umbriel-shaders"
          "notfinaldev/spotify"
          "goatnath/spotify-lyrics"
        ];
        settings.bar.default = {
          margin_ends = 0;
          start = [
            "launcher"
            "workspaces"
            "airpods"
          ];
          center = [ "clock" ];
          end = [
            "media"
            "spotify-lyrics"
            "umbriel-displays"
            "vpn-manager"
            "umbriel-companion"
            "umbriel-shaders"
            "tray"
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "power_profile"
            "battery"
            "control-center"
            "session"
          ];
        };
        settings.widget = {
          airpods.type = "harveywuk/airpods:airpods";
          spotify-lyrics.type = "goatnath/spotify-lyrics:lyrics";
          umbriel-displays.type = "prponkshe/umbriel-displays:bar";
          vpn-manager.type = "andrewdems/vpn-manager:bar";
          umbriel-companion.type = "noctalia/umbriel-companion:bar";
          umbriel-shaders.type = "barrulus/umbriel-shaders:shaders-bar";
        };
      };
    };
  };
}
