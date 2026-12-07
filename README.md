# 🏠 NixConf
> *Declarative, wrapped and impermanent NixOS desktop with niri*

![NixOS](https://img.shields.io/badge/NixOS-5277C3?style=for-the-badge&logo=nixos&logoColor=white)
![niri](https://img.shields.io/badge/niri-scrollable_tiling-b4befe?style=for-the-badge&logo=wayland&logoColor=black)
![Catppuccin](https://img.shields.io/badge/Catppuccin-Mocha-b4befe?style=for-the-badge)

## ✨ Overview

This configuration provides a minimalist and fully declarative desktop based on:
- **NixOS** (26.11) managed as a flake
- **niri** as Wayland compositor
- **nix-wrapper-modules**: every application is wrapped with its own configuration, one file per app, no Home Manager
- **Impermanence**: the root is wiped at every boot, only what is declared persists
- **LUKS2 + TPM2 + btrfs**, partitioned declaratively with disko

### 🖥️ Environment
- **WM**: niri (Wayland compositor)
- **Terminal**: Kitty
- **Shell**: Zsh + Starship
- **Editor**: Neovim (wrapped, no Nixvim)
- **Launcher**: Rofi
- **Bar**: Waybar
- **Notifications**: Mako
- **Lock screen**: Hyprlock
- **Theming**: Catppuccin Mocha

## 📁 Structure

```
.
├── flake.nix                    # Inputs, single nixpkgs, mkHost, flake-parts
├── flake.lock
├── vars.nix                     # Your username, disk, GPU, SSH keys...
├── assets/
│   └── wallpaper.jpg
├── hosts/
│   └── desktop/
│       ├── default.nix          # Session (niri, greetd), apps, stateVersion
│       ├── disko.nix            # LUKS2 + btrfs layout
│       ├── impermanence.nix     # Root wipe at boot + persisted paths
│       └── hardware-configuration.nix
└── modules/
    ├── nixos/                   # System base, no application
    │   ├── boot.nix
    │   ├── ...
    │   .
    └── wrap/                    # One wrapped application = one file
        ├── niri.nix
        ├── ...
        .
```

## 🚀 Installation

> ⚠️ **disko erases the target disk.** Double-check `vars.disk` before step 4.

### Prerequisites

- NixOS minimal ISO booted in **UEFI** mode
- Ethernet connection
- A TPM 2.0 chip

### Steps

```sh
# 1. Root shell with flakes enabled
sudo -i
export NIX_CONFIG="experimental-features = nix-command flakes"

# 2. Fetch the config and find your disk
git clone https://github.com/NalonOff/nixconf /root/nixconf && cd /root/nixconf
ls -l /dev/disk/by-id

# 3. Edit username, fullName, email, gpu, disk, sshKeys
nano vars.nix

# 4. Partition, encrypt (asks for a LUKS passphrase) and mount on /mnt
nix run github:nix-community/disko -- --mode destroy,format,mount --flake .#desktop

# 5. Password hash, read at boot (replace <username>)
mkdir -p /mnt/persist/secrets
nix shell nixpkgs#mkpasswd -c mkpasswd -m yescrypt > /mnt/persist/secrets/<username>.hash
chmod 600 /mnt/persist/secrets/<username>.hash

# 6. Keep the config in your home, then install
mkdir -p /mnt/home/<username>
cp -r /root/nixconf /mnt/home/<username>/nixconf
nixos-install --flake /mnt/home/<username>/nixconf#desktop --no-root-passwd
chown -R 1000:1000 /mnt/home/<username>

# 7. Reboot, unlock with your passphrase, log in
reboot
```

### TPM2 enrollment

Once booted, bind the disk to the TPM (the passphrase stays as fallback):

```sh
sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 $(sudo blkid -t TYPE=crypto_LUKS -o device)
```

Reboot: the disk now unlocks without a passphrase.

## 🔧 Configuration

### ⚙️ vars.nix

Everything personal lives in `vars.nix`, nowhere else:

| Variable | Purpose |
|----------|---------|
| `username` | Login name, also names `/persist/secrets/<username>.hash` |
| `fullName`, `email` | Git identity |
| `gpu` | `"nvidia"` or `"amd"`: selects `modules/nixos/<gpu>.nix` |
| `disk` | Target disk, by-id path. **disko erases it** |
| `sshKeys` | Public keys allowed to log in over SSH (empty list: nobody) |

### Adding a wrap

`flake.nix` defines **one** `pkgs` (unfree allowed) shared by the system and every wrapper.
`modules/wrap` is loaded by [import-tree](https://github.com/denful/import-tree) as flake-parts modules.
Each `flake.wrappers.<app>` becomes `packages.<system>.<app>` through [nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules), then is installed from `hosts/desktop/default.nix`.
Wraps reference each other through `self.packages`:

Create `modules/wrap/<app>.nix`:

```nix
{ self, ... }:
{
  flake.wrappers.<app> = { wlib, pkgs, lib, ... }:
    let
      wraps = self.packages.${pkgs.stdenv.hostPlatform.system};
      inherit (wraps) <dependency>;
    in
    {
      imports = [ wlib.wrapperModules.<app> ];

      settings = { };
    };
}
```

Without dependency, use `{ ... }:` and `{ wlib, ... }:` instead (see `starship.nix`). Then `git add` the file (a flake only sees tracked files), test with `nix build .#<app>` and `nix run .#<app>`, and add the package to `environment.systemPackages` in `hosts/desktop/default.nix`.

### Adding a host

1. Copy `hosts/desktop` to `hosts/<name>` and adapt `disko.nix` and `hardware-configuration.nix`
2. Register it in `flake.nix`: `<name> = mkHost "<name>";`
3. Build it with `sudo nixos-rebuild boot --flake .#<name>`

## 💾 Persistence

The `@` btrfs subvolume (`/`) is **recreated empty at every boot**. Only these survive:

| Subvolume | Mounted on | Content |
|-----------|------------|---------|
| `@home` | `/home` | Your files |
| `@nix` | `/nix` | The store |
| `@persist` | `/persist` | Declared system state |

Declared in `hosts/desktop/impermanence.nix`: `/var/log`, `/var/lib/nixos`, coredumps, systemd timers, NetworkManager connections, `/etc/machine-id` and the SSH host keys. The password hash is read from `/persist/secrets/<username>.hash`.

To keep something else, add its path to `environment.persistence."/persist"`.

## 🛠️ Useful Commands

```sh
rbb <host>        # nixos-rebuild boot for ~/nixconf#host (reboot to apply)
update            # nix flake update, then rbb

nix build .#<app> # build one wrapped app
nix run .#<app>   # run it
nix flake check   # check the whole flake
```

---
<div align="center">

*Made with ❤️ and a lot of patience...*

</div>
