{ config, lib, ... }: {
  config = lib.mkIf config.cfi2017.graphical.niri.enable {
    home-manager.users.${config.cfi2017.user.name} = { pkgs, ... }: {
      programs.wlogout = {
        enable = true;
        layout = [
          {
            label = "lock";
            action = "${pkgs.hyprlock}/bin/hyprlock";
            text = "Lock";
            keybind = "l";
          }
          {
            label = "reboot";
            action = "systemctl reboot";
            text = "Reboot";
            keybind = "r";
          }
          {
            label = "shutdown";
            action = "systemctl poweroff";
            text = "Shutdown";
            keybind = "s";
          }
          {
            label = "logout";
            action = "niri msg action quit";
            text = "Logout";
            keybind = "e";
          }
          {
            label = "suspend";
            action = "systemctl suspend";
            text = "Suspend";
            keybind = "u";
          }
        ];
      };
    };
  };
}
