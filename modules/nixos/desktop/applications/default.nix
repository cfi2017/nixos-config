{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./antigravity.nix
    ./gaming.nix
  ];

  config = {
    home-manager.users.${config.cfi2017.user.name} = {
      home.packages = [
        pkgs.discord
        pkgs.google-chrome
        pkgs.obsidian
        pkgs.wireshark
        pkgs.headlamp
        inputs.sable.packages.${pkgs.stdenv.hostPlatform.system}.sable-desktop
        pkgs.signal-desktop
        pkgs.spotify
        pkgs.citrix-workspace
        pkgs.keepassxc
        # pkgs.libreoffice
        # pkgs.super-productivity
      ];
    };
  };
}
