<div align="center">

# datsfilipe dotfiles

<img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/datsfilipe/dotfiles?colorA=32302f&colorB=d79921&style=for-the-badge&logo=github">
<img alt="GitHub issues" src="https://img.shields.io/github/issues/datsfilipe/dotfiles?colorA=32302f&colorB=d79921&style=for-the-badge&logo=github">

<br>
<br>

![Gruvbox desktop with wallpaper and status bar](./assets/preview.png)

![Gruvbox desktop with system stats panel](./assets/preview2.png)

</div>

## Structure

```
.
├── assets
├── hosts
│   ├── dtsf-laptop
│   ├── dtsf-mac
│   ├── dtsf-pc
│   └── dtsf-server
├── lib
├── modules
│   ├── core
│   │   ├── boot
│   │   ├── misc
│   │   ├── nix
│   │   ├── security
│   │   ├── shell
│   │   ├── system
│   │   └── user
│   ├── desktop
│   │   ├── addons
│   │   ├── display-manager
│   │   ├── fonts
│   │   ├── wallpaper
│   │   └── window-manager
│   ├── editors
│   ├── hardware
│   │   ├── audio
│   │   ├── bluetooth
│   │   ├── machine
│   │   ├── monitors
│   │   └── nvidia
│   ├── programs
│   ├── secrets
│   ├── services
│   └── themes
├── outputs
│   ├── aarch64-darwin
│   │   └── src
│   └── x86_64-linux
│       └── src
├── pkgs
├── scripts
└── vars
```

### General directories

- `assets`: images and other assets used in the README.
- `hosts`: hosts definitions (entry points for configurations).
- `lib`: utility functions, including the recursive module scanner (`file.nix`).
- `modules`: feature-based configuration modules (Vertical Slices).
  - `core`: base system definitions (boot, nix settings, security).
  - `desktop`: window managers (niri, i3, sway), addons, wallpaper, and desktop-specific configs.
  - `editors`: text editor configurations (neovim).
  - `hardware`: hardware abstraction (audio, bluetooth, nvidia).
  - `programs`: gui apps, cli tools, and terminal emulators.
  - `secrets`: secrets module using sops.
  - `services`: service modules such as Ollama.
  - `themes`: centralized theming logic.
- `outputs`: NixOS and nix-darwin host outputs.
- `pkgs`: custom packages and scripts.
- `scripts`: maintenance and utility scripts.
- `vars`: global variables used in the config.

### General slices

The repository uses a **Vertical Slice** architecture. Instead of separating by layer (home/system), files are organized by feature.

  - **File Naming Convention**:
      - `os.nix`: Contains **NixOS** configurations (services, drivers, portals, users).
      - `user.nix`: Contains **Home Manager** configurations (programs, dotfiles, themes).
      - `default.nix`: Shared logic or variables.
  - **Module Categories**:
      - `core`: Essential system components required for the OS to function.
      - `desktop`: Everything related to the graphical environment.
      - `hardware`: Hardware-specific configurations.
      - `programs`: User-facing applications.
      - `themes`: Theming logic applicable to both OS and User layers.

### Usage

- Host definitions live in `hosts/`; feature modules are enabled per host.
- `nixos-generate-config` can be used to generate a new host hardware configuration file.
- `flake.nix` is the authoritative definition of the repository inputs and outputs.

## Star History

<a href="https://star-history.com/#datsfilipe/dotfiles&Date">
<picture>
<source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=datsfilipe/dotfiles&type=Date&theme=dark" />
<source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=datsfilipe/dotfiles&type=Date" />
<img alt="Star History Chart" src="https://api.star-history.com/svg?repos=datsfilipe/dotfiles&type=Date" />
</picture>
</a>
