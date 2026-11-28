# My .dot files for NixOS

This is still a work-in-progress. More information will follow.

## Structure

- `hosts/<name>/` — per-machine entrypoints (`configuration.nix`, `home.nix`, hardware scan).
- `modules/nixos/` — system-level modules (hardware, core system settings, desktop enablement, `my.wm` selection).
- `modules/home-manager/` — user-level (home-manager) modules.
  - `desktop/` — one module per desktop (`hyprland.nix`, `niri.nix`, `gnome.nix`), plus `serpantinum.nix`, the shell shared by Hyprland and niri.
  - `keybinds.nix` — `my.keybinds`, the single keybind table every desktop renders from.
  - `programs/<name>/` — a toggleable, themeable program (e.g. `kitty`, `zsh`, `spicetify`), selected via `my.programs.<name>`.

## Desktops

`my.wm` picks the compositor (`hyprland`, `niri` or `gnome`); GNOME is always available from GDM as well.
Hyprland and niri both run the [serpantinum](https://github.com/ilyamiro/serpantinum) shell and share
`my.monitors`, `my.transparentApps`, `my.keybinds`, the system XKB layout and `my.noHardwareCursors`.

A keybind is written once, e.g. `my.keybinds.launcher.key = "Mod+R";`, and each desktop renders it with its
own action: `spawn` runs everywhere, `shell` runs a `serpantinum` subcommand on Hyprland/niri, and
`hyprland`/`niri`/`gnome` give a native action for that desktop.

## TODO

- GTK styling
- MangoWC setup
- DriftWM
- Declarative fan control (is this even possible?)

## CREDIT

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): The desktop shell, and its Hyprland/niri configs
- [Theaninova/TheaninovOS](https://github.com/Theaninova/TheaninovOS): A great approach to handling multiple WMs/packages with options
- [Astromations/Hazy](https://github.com/Astromations/Hazy): The "Hazy" Spicetify theme
- [Gerg-L/spicetify-nix](https://github.com/Gerg-L/spicetify-nix): Home-manager module for Spicetify
