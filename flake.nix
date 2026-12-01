{
  description = "cfi2017 NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";

    nixpkgs-master.url = "github:nixos/nixpkgs";

    nixpkgs-25-05.url = "github:NixOS/nixpkgs/nixos-25.05";

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # core flakes
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Wayland session utilities
    hyprlock = {
      url = "github:hyprwm/hyprlock";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Use the latest commits already present in the Noctalia Cachix cache.
    # Keep Umbriel's nixpkgs input independent so the cache store paths match.
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };
    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel/cachix";
    };
    librepods = {
      url = "github:harveywuk/librepods";
      flake = false;
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sable = {
      url = "git+https://git.sable.moe/SableClient/sable-next?ref=refs/tags/latest";
    };

    # Catpuccin theming
    nix-colors = {
      url = "github:misterio77/nix-colors";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Others
    nur.url = "github:nix-community/NUR";
    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # microsoft-azurevpnclient = {
    #   url = "github:cfi2017/flake-microsoft-azurevpnclient";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    vicinae = {
      url = "github:vicinaehq/vicinae";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    multi-profile = {
      url = "github:cfi2017/multi-profile";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.zen-browser.follows = "zen-browser";
    };

    zammad-tui = {
      url = "github:cfi2017/zammad-tui";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    whisper-relay = {
      url = "github:cfi2017/whisper-relay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # private flakes
    ida-pro-flake = {
      url = "git+ssh://git@github.com/cfi2017/ida-pro-flake?lfs=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # binaryninja-flake = {
    #   url = "git+ssh://git@github.com/cfi2017/binaryninja-flake?lfs=1";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # CTF Tooling
    # berg-cli = {
    #   url = "github:TeamM0unt41n/berg-cli";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # burpsuite = {
    #   url = "github:xiv3r/Burpsuite-Professional";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    private-work = {
      url = "git+ssh://git@github.com/cfi2017/private-work-nixos-configs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://vicinae.cachix.org"
      "https://wazuh.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
      "wazuh.cachix.org-1:NflEnqc62gXNPSzRtdOmuzDyfGK7yrTc6C2znraX3B8="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      noctalia-greeter,
      ida-pro-flake,
      zen-browser,
      impermanence,
      nix-index-database,
      hyprlock,
      nur,
      nix-colors,
      catppuccin,
      sops-nix,
      disko,
      zammad-tui,
      multi-profile,
      vicinae,
      whisper-relay,
      # binaryninja-flake,
      pre-commit-hooks,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" ];

      lib =
        system:
        nixpkgs.lib.recursiveUpdate (import ./lib {
          pkgs = nixpkgs.legacyPackages.${system};
          lib = nixpkgs.lib;
        }) nixpkgs.lib;

      privateModules = [
      ]
      ++ (nixpkgs.lib.optionals (inputs ? private-work) [
        inputs.private-work.nixosModules.default
        (
          {
            lib,
            pkgs,
            ...
          }:
          {
            # Wazuh 4.14.7 vendors a libbpf version that is not const-correct
            # under GCC 16. Its bpftool build enables -Werror, turning the new
            # diagnostic into a hard failure.
            services.wazuh-agent.package = lib.mkForce (
              inputs.private-work.inputs.wazuh-agent.packages.${pkgs.stdenv.hostPlatform.system}.wazuh-agent.overrideAttrs
                (old: {
                  env = (old.env or { }) // {
                    NIX_CFLAGS_COMPILE = (old.env.NIX_CFLAGS_COMPILE or "") + " -Wno-error=discarded-qualifiers";
                  };
                })
            );
          }
        )
      ]);

      sharedModules = [
        (
          {
            inputs,
            outputs,
            lib,
            config,
            pkgs,
            ...
          }:
          {
            nixpkgs = {
              overlays = [
                (import ./overlays { inherit inputs; }).additions
                (import ./overlays { inherit inputs; }).stable-packages
                (import ./overlays { inherit inputs; }).package-fixes
                (import ./overlays { inherit inputs; }).force-latest
                zammad-tui.overlays.default
              ];
            };
          }
        )

        ./modules/shared
      ];
      nixosModules = [
        sops-nix.nixosModules.sops
        impermanence.nixosModule
        home-manager.nixosModules.home-manager
        catppuccin.nixosModules.catppuccin
        noctalia-greeter.nixosModules.default
        nur.modules.nixos.default
        vicinae.nixosModules.default
        nix-index-database.nixosModules.default
        # inputs.microsoft-azurevpnclient.nixosModules.default
        # binaryninja-flake.nixosModules.binaryninja

        ./modules/nixos
      ];
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        (import ./pkgs { inherit pkgs; })
        // {
          # NDG currently loses source-path context with this Nixpkgs revision.
          # Keep the documentation available as a package without making every
          # flake check depend on its broken module-options generator.
          docs = pkgs.runCommandLocal "cfi2017-docs" { } ''
            cp -r ${./docs} "$out"
          '';
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default =
            with pkgs;
            mkShell {
              inherit (self.checks.${system}.pre-commit-check) shellHook;
              NIX_CONFIG = "experimental-features = nix-command flakes";
            };
        }
      );

      formatter = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        pkgs.nixfmt
      );

      checks = forAllSystems (system: {
        pre-commit-check = pre-commit-hooks.lib.${system}.run {
          src = ./.;
          hooks = {
            statix.enable = false;
            nixfmt.enable = true;
          };
        };
      });

      overlays = import ./overlays { inherit inputs; };

      nixosConfigurations = {
        e14 = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
            lib = lib "x86_64-linux";
          };
          modules = privateModules ++ sharedModules ++ nixosModules ++ [ ./machines/e14/default.nix ];
        };
        t14 = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
            lib = lib "x86_64-linux";
          };
          modules =
            privateModules
            ++ sharedModules
            ++ nixosModules
            ++ [
              disko.nixosModules.disko
              ./machines/t14/default.nix
            ];
        };
        wsl = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit outputs;
            inputs = builtins.removeAttrs inputs [ "private-work" ];
            lib = lib "x86_64-linux";
          };
          # WSL is not a bare-metal host: skip ./modules/nixos and take only the
          # external modules the shared layer depends on.
          modules =
            sharedModules
            ++ [
              sops-nix.nixosModules.sops
              home-manager.nixosModules.home-manager
              nix-index-database.nixosModules.default
              ./machines/wsl/default.nix
            ];
        };
      };
    };
}
