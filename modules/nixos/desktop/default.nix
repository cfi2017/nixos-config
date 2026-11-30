{
  config,
  lib,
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
    # Keep Umbriel selected by default while still allowing a host to set a
    # normal-priority defaultSession of its own.
    services.displayManager.defaultSession = lib.mkOverride 900 "umbriel";

    services.displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        session.default = "umbriel";
        keyboard.layout = "ch";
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
