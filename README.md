### Machines

At the top level, the `machines/` directory defines the individual hosts. Each machine has a dedicated file (e.g., `machines/e14/default.nix`) that specifies its hardware configuration, network settings, and which modules to import. This is where you would define things like disk layouts, graphics drivers, and other host-specific parameters.

For a fresh NixOS laptop, follow the [new-laptop onboarding guide](docs/onboarding-new-laptop.md). It covers the current ZFS/impermanence layout and bootstrapping SOPS with the authorized YubiKey before the first install.

### Modules

The core logic is organized in the `modules/` directory, which is split into three categories:

- **Shared Modules** (`modules/shared`): This is the foundation for all systems, regardless of the operating system. It includes common configurations for `home-manager`, development tools (`development/`), base system settings (`config/`), and essential utilities like ZSH, Git, and SSH (`utils/`). These modules ensure a consistent user experience across every machine.

- **NixOS Modules** (`modules/nixos`): These modules are specific to Linux hosts. They handle system-level concerns like network connectivity (`connectivity/`), the desktop environment (Niri, applications, theming in `desktop/`), storage with ZFS (`storage/`), and virtualization with Docker and KVM (`virtualization/`).

### Additional Components

- **lib/**: A collection of custom helper functions and utilities that are used throughout the flake.
- **overlays/**: Overlays are used to modify or extend the `nixpkgs` package set with custom packages or versions.
- **pkgs/**: Custom packages and derivations that are not available in other sources.
- **secrets/**: Contains secret files encrypted with SOPS, which are securely decrypted at build time.

### Alternative desktop profile

Noctalia Greeter offers both Niri and Umbriel at login. Umbriel is the default
session; Noctalia starts with it. To make Niri the default again, set
`services.displayManager.defaultSession = "niri";`.
The portrait Legion and Samsung displays use vertical scrolling in Umbriel,
with `Mod+WheelUp` / `Mod+WheelDown` to move through windows.

### Umbriel shortcuts

Noctalia provides the clipboard history and screenshot editor in the default
Umbriel session. `Mod+Alt+V` opens clipboard history; `Print` starts a region
capture, `Ctrl+Print` captures the focused display, and `Alt+Print` captures
the focused window. Screenshots are saved to `~/pictures/screenshots/` and
open in Noctalia's annotator. `Mod+Alt+L` uses Noctalia's lock screen.

When a dock output disconnects, Umbriel preserves evacuated workspaces and
their original layout rules on a temporary output. A workspace can therefore
keep its previous scrolling direction until it returns to its original output
or is recreated.

### niri Cheat Sheet

`Mod` is the **Super** key. Bindings are defined in
`modules/nixos/desktop/desktop-environment/niri.nix`. Press
`Mod+F1` at any time to show the live hotkey overlay.

**Apps & session**

| Keys | Action |
| --- | --- |
| `Mod+Return` | Open terminal (kitty) |
| `Mod+D` | App launcher (fuzzel) |
| `Mod+Alt+E` | File manager (yazi in kitty) |
| `Mod+Alt+V` | Clipboard history (cliphist → fuzzel) |
| `Mod+Alt+N` | Toggle notification centre (swaync) |
| `Mod+Alt+L` | Lock screen (hyprlock) |
| `Mod+Shift+Q` | Close focused window |
| `Mod+Shift+E` | Quit niri (exit session) |
| `Mod+Shift+P` | Power off monitors |
| `Mod+F1` | Show hotkey overlay |

The screen also auto-locks on idle (hypridle → hyprlock). Laptop volume,
microphone, and brightness keys (`XF86Audio*`, `XF86MonBrightness*`) work too,
including while locked.

**Focus (niri is a scrollable-tiling WM — windows live in horizontal columns)**

| Keys | Action |
| --- | --- |
| `Mod+H` / `Mod+L` | Focus column left / right |
| `Mod+J` / `Mod+K` | Focus window down / up (within a column) |
| `Mod+1` … `Mod+9` | Focus workspace 1–9 |

**Move windows & columns**

| Keys | Action |
| --- | --- |
| `Mod+Shift+H` / `Mod+Shift+L` | Move column left / right |
| `Mod+Shift+J` / `Mod+Shift+K` | Move window down / up |
| `Mod+Shift+1` … `Mod+Shift+9` | Move column to workspace 1–9 |

**Layout & sizing**

| Keys | Action |
| --- | --- |
| `Mod+R` | Cycle preset column widths (⅓ → ½ → ⅔) |
| `Mod+F` | Maximize column |
| `Mod+Shift+F` | Fullscreen window |
| `Mod+V` | Toggle floating |
| `Mod+Ctrl+H` / `Mod+Ctrl+L` | Shrink / grow column width by 10% |
| `Mod+Ctrl+K` / `Mod+Ctrl+J` | Shrink / grow window height by 10% |

**Screenshots** (saved to `~/pictures/screenshots/`)

| Keys | Action |
| --- | --- |
| `Print` | Interactive region screenshot |
| `Ctrl+Print` | Whole screen |
| `Alt+Print` | Focused window |

# Rustic backups

The optional `cfi2017.backup.rustic` service backs up every enabled
impermanence storage root.

Add a multiline SOPS secret named `backup/rustic/environment` to
`secrets/secrets.yaml`. For an S3-compatible OpenDAL repository it should have
the following EnvironmentFile format (the repository password deliberately
does not belong in this secret):

```text
RUSTIC_REPOSITORY=opendal:s3
OPENDAL_BUCKET=my-bucket
OPENDAL_REGION=eu-central-1
OPENDAL_ENDPOINT=https://s3.example.com
OPENDAL_ACCESS_KEY_ID=example-access-key
OPENDAL_SECRET_ACCESS_KEY=example-secret-key
OPENDAL_DISABLE_EC2_METADATA=true
```

`OPENDAL_ROOT` must not be placed in the shared secret. The module derives it
from `config.networking.hostName`, so the `e14` host uses `/e14`, and exports it
after loading the environment file. It can be overridden declaratively when
needed:

```nix
cfi2017.backup.rustic.repositoryRoot = "/custom-prefix";
```

The endpoint is optional for AWS S3. The repository password is intentionally
not stored in SOPS. Generate a random password and encrypt it directly to the
age recipient for this one host plus every YubiKey that should be able to
recover it:

```bash
age-plugin-yubikey --list
rage-keygen -y ~/.config/sops/age/keys.txt
openssl rand -base64 48 | rage --armor \
  --recipient age1HOST... \
  --recipient age1yubikey1FIRST... \
  --recipient age1yubikey1SECOND... \
  --output secrets/t14-rustic-password.age
```

The resulting file contains only public-key-encrypted ciphertext and can be
committed with the configuration. Keeping it outside the Rustic repository is
important: otherwise recovery would require the password in order to retrieve
the encrypted password. Do not add the password or this envelope to SOPS; its
broader recipient list is intentionally not part of the backup trust boundary.

Then enable the service on the matching host:

```nix
cfi2017.backup.rustic = {
  enable = true;
  encryptedPasswordFile = ../../secrets/t14-rustic-password.age;
  # Defaults to config.sops.age.keyFile. Override this if the host uses a
  # dedicated backup identity.
  hostIdentityFile = "/path/to/this-hosts/age-identity";
};
```

The timer runs daily by default, initializes an empty repository on its first
run, and applies the configured retention policy after each successful backup.
Rustic invokes `rage` at runtime through its password-command interface. The
host identity permits unattended backups; any configured YubiKey recipient can
decrypt the same envelope for recovery. The plaintext password is never
written to disk or placed directly in the service environment.

Rust `target` directories, `node_modules`, and directories containing a
`pyvenv.cfg` marker are excluded by default. Additional exclusions can be
declared with `cfi2017.backup.rustic.excludeGlobs` or
`cfi2017.backup.rustic.excludeIfPresent`.
Test it with `sudo systemctl start rustic-backup.service` and inspect it with
`journalctl -u rustic-backup.service`.
