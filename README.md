# Kitty setup

A terminal setup with Kitty, Zsh, Starship, Neovim, Helix, btop, bat, tmux, Fastfetch, OpenCode, and colorful command-line tools for Arch Linux and Fedora. The whole setup shares a **Rosé Pine** theme with a translucent glass Kitty background (`0.95` opacity + blur), keeping full-screen TUIs translucent too. Starship uses a right-facing prompt arrow in warm rose/gold, and JetBrainsMono Nerd Font is used (with the bundled Fantasque Nerd Font also deployed).

![Kitty terminal with Rosé Pine theme and Fastfetch dashboard](
  ./terminal_screenshot.png
)

## Fastfetch

The setup includes a **Smart Fastfetch Dashboard** (`ff` / `ffw`) that adapts to terminal width:

- **`ff`**: Width-aware Fastfetch card dashboard with cascade animation
  - Wide terminals (156+ cols): 104-column centered Arch logo + full system info cards
  - Medium terminals (145-155 cols): Logo with padding adjustment
  - Narrow terminals (<105 cols): 68-column compact cards without logo

- **`ffw`**: Opens a live-updating Fastfetch split window while keeping keyboard focus in your current shell

- **Auto-startup**: Fastfetch can be configured to auto-run on shell launch (disabled by default, see `.zshrc`/`.bashrc` for setup)

- **Width adaptation**: The dashboard automatically resizes based on available terminal columns, providing optimal layout regardless of screen size

- **`ff --config fastfetch/config-minimal.jsonc`**: Minimal mode showing only the Arch logo (40 chars wide)

- **`ff --config fastfetch/config-compact.jsonc`**: Compact layout for narrow terminals

- **`ff --config fastfetch/config.jsonc`**: Wide layout with full system information

Shell startup and `ff` run a width-aware Fastfetch card dashboard with cascade animation (`ffw` opens a live-updating split), `cat` uses `bat -pp` for syntax highlighting, `grep`/`diff`/`ip` use colored output, `grc` colorizes system commands, `of` runs `onefetch` in git repos, and `lolcat` is available for rainbow output.

## Install

From this directory, run:

```sh
./install.sh
```

The installer auto-detects your package manager (Arch Linux via `pacman` or Fedora via `dnf`), checks installed packages, and asks for confirmation before executing commands. It uses sudo for package management, installs Zsh plugins and Starship, deploys the bundled font, copies the configurations, and sets Zsh as the login shell. It backs up any existing files it replaces under `~/.config/kitty-setup-backups/`. Internet access is needed for packages and downloads.

To run without interactive prompts, pass the `-y` or `--yes` flag (`./install.sh -y`). Do not run it with `sudo`; it requests sudo only for package installation and uses your account for configuration files.

## Useful Kitty shortcuts

`Ctrl+Shift+Enter` creates a horizontal split; `Ctrl+Shift+-` creates a vertical split. Use `Ctrl+Shift+H/J/K/L` to move between panes, `Ctrl+Shift+T` for a tab, `Alt+1..9` to switch tabs, and `Ctrl+Shift+F5` to reload Kitty's config.

Use `Ctrl+Shift+A` followed by `M` or `L` to adjust background opacity on the fly. Run `dev` in a shell to open a new Kitty window loaded with `~/.config/kitty/sessions/dev.session`.

## System updates

The installer deploys `bin/update` to `~/.local/bin/update`. On Arch Linux, run `update` to open the interactive system maintenance menu. Use `update --help` for options such as `--full`, `--selective`, `--clean`, `--list`, `--mirrors`, and `--dry-run`. The command supports configuration in `~/.config/update-system.conf`.

## Restore or remove

To restore files from the most recent install backup:

```sh
./uninstall.sh --restore-latest
```

Files currently in the way are saved under `~/.config/kitty-setup-restore-snapshots/` before restoration. To remove unchanged setup files, run `./uninstall.sh` in a terminal and confirm, or use `./uninstall.sh --yes`.
