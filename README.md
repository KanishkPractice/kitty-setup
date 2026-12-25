# Kitty Setup

A Rosé Pine terminal and CLI setup for Arch Linux and Fedora. It configures Kitty, Zsh, Starship, Neovim, Helix, btop, bat, and Fastfetch with a matching Rosé Pine palette. Kitty uses JetBrainsMono Nerd Font Mono at 13 pt, 0.98 background opacity, and no blur.

## Preview

![Arch Linux on KDE Plasma running Kitty with the Rosé Pine Fastfetch dashboard](terminal_screenshot_20261222.png)

## Install

```sh
git clone git@github.com:Kanishkchahar/kitty.git
cd kitty
./install.sh
```

The installer checks for Arch Linux or Fedora, asks before installing packages or changing your login shell, and backs up replaced configuration files. Use `./install.sh --yes` to skip confirmation prompts. Run it as your normal user; it requests administrator access only when installing system packages.

## Fastfetch

The `ff` command chooses a Rosé Pine layout for the terminal width: the original gradient Arch logo and grouped system, hardware and workspace details at 110 columns, a compact view from 60 columns, and a minimal view below that. Rendering is immediate, with no artificial startup delay.

Bash and Zsh show the same responsive layout as `ff` on startup, once per shell (except inside tmux). Set `KITTY_SETUP_FASTFETCH=0` before sourcing your shell configuration to disable it. `fastfetch` still accepts its usual options; `ff` accepts explicit options too:

```sh
ff --config ~/.config/fastfetch/config.jsonc          # full dashboard
ff --config ~/.config/fastfetch/config-compact.jsonc  # compact view
ff --config ~/.config/fastfetch/config-minimal.jsonc  # minimal view
```

## AMD GPU monitor

On Arch, the installer includes `amdgpu_top`. Run `amdgpu_top` to monitor AMD
GPU activity, memory, processes, and sensors, or `amdgpu_top --smi` for a compact
view. The launcher in `bin/amdgpu_top` is installed to `~/.local/bin` and defaults
to `--dark`, avoiding the application's default white background. Restart the
monitor after installing the launcher. Explicit `--light` and `--dark` options
are preserved.

Version 0.11.5 hardcodes its TUI palette; dark mode uses gray and teal and does
not fully inherit Kitty's Rosé Pine colors. Press `T` inside the full TUI to
toggle light/dark mode. On Fedora, install the system binary separately if
available; the launcher expects `/usr/bin/amdgpu_top`.

## System updates

On Arch Linux, run `update` for the maintenance menu. Use `update --help` to see options, including `--full`, `--selective`, `--clean`, `--list`, `--mirrors`, and `--dry-run`.

The dashboard shows animated progress and a summary of each step. Animations are enabled in interactive terminals; set `ANIMATIONS=false` in `~/.config/update-system.conf` to turn them off. `NO_COLOR=1` disables colors, and redirected output stays free of terminal control sequences. Use `update --full --dry-run --yes` to preview a full run.

## Restore or uninstall

Restore the latest installer backup with:

```sh
./uninstall.sh --restore-latest
```

Remove unchanged setup files with `./uninstall.sh` and confirm when prompted.

Uninstall uses the file records from installations made with this version. Files from earlier installations without a record are preserved.

## Dolphin folder and file icons

The installer includes **Kaze-WhiteSur**, combining WhiteSur’s macOS-style folders and file-type icons with existing Kaze-dark app icons. Select **Kaze-WhiteSur** in KDE System Settings → Colors & Themes → Icons after installation. The installer does not switch your active icon theme. This selection also affects other applications using the desktop icon theme.

See [theme source and license details](icons/Kaze-WhiteSur/README.md).
