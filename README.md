# Kitty setup

A terminal setup with Kitty, Zsh, Starship, Neovim, Fastfetch, and colorful command-line tools for Arch Linux and Fedora. Kitty uses an opaque pure-black background (`1.0` opacity) and vivid Tokyo Night Storm colors, a right-facing Starship prompt arrow, and JetBrainsMono Nerd Font (with the bundled Fantasque Nerd Font also deployed).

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
