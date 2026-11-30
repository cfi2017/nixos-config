{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./desktop-environment
    ./theme.nix
    ./applications
    ./sound.nix
    ./laptop.nix
  ];

  options.cfi2017.graphical = {
    enable = lib.mkEnableOption "graphical environment";
    laptop = lib.mkEnableOption "laptop configuration";
  };

  # TODO: Create a nicer options structure
  config = lib.mkIf config.cfi2017.graphical.enable {
    # Override Niri's fallback session while still allowing a host to set a
    # normal-priority defaultSession of its own.
    services.displayManager.defaultSession = lib.mkOverride 900 "umbriel";

    services.greetd = {
      enable = true;
      settings.default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --sessions /run/current-system/sw/share/wayland-sessions --default-session ${config.services.displayManager.defaultSession}";
        user = "greeter";
      };
    };

    cfi2017 = {
      graphical = {
        # Keep both sessions available in the login manager; Umbriel is the
        # configured default session.
        umbriel.enable = lib.mkDefault true;
        niri.enable = lib.mkDefault true;
        hyprlock.enable = lib.mkDefault config.cfi2017.graphical.niri.enable;
        hypridle.enable = lib.mkDefault config.cfi2017.graphical.niri.enable;
        waybar.enable = lib.mkDefault config.cfi2017.graphical.niri.enable;
        swaync.enable = lib.mkDefault config.cfi2017.graphical.niri.enable;
        xdg.enable = lib.mkDefault true;
        fuzzel.enable = lib.mkDefault true;
        key_management.enable = lib.mkDefault true;
        theme.enable = lib.mkDefault true;
        sound.enable = lib.mkDefault true;
      };
    };
  };
}
