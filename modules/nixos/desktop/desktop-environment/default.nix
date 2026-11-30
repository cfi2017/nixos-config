{ inputs, ... }:
{
  imports = [
    inputs.umbriel.nixosModules.default
    ./niri.nix
    ./umbriel.nix
    ./waybar.nix
    ./hypridle.nix
    ./hyprlock.nix
    ./wlogout.nix
    ./swaync.nix
    ./fuzzel.nix
    ./keyring.nix
    ./xdg.nix
  ];
}
