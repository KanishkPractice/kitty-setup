# Quick reference

Install the complete setup by running `./install.sh` from this directory. It checks whether Arch Linux (`pacman`) or Fedora (`dnf`) is present, prompts for confirmation before executing actions, installs packages, fonts, shell plugins, and configuration files, and sets Zsh as the login shell (use `-y` or `--yes` to auto-confirm). Existing files replaced by the installer are backed up in `~/.config/kitty-setup-backups/`.

## Kitty

The terminal uses a nearly opaque **Rosé Pine** background (`0.92` opacity, no blur) over `#191724`, a floating rounded pill tab bar, and **CaskaydiaCove Nerd Font Mono** at `13 pt` with normal line spacing and a slashed zero. Arch and Fedora installers install the selected font from their package repositories. Starship uses a warm rose/gold prompt. `Ctrl+Shift+A` then `M` or `L` changes opacity; `D` restores the configured 0.92 default and `1` makes it solid. New Kitty windows start at 137 columns × 33 rows.

| Shortcut | Action |
| --- | --- |
| `Ctrl+Shift+Enter` | Horizontal split |
| `Ctrl+Shift+-` | Vertical split |
| `Ctrl+Shift+H/J/K/L` | Move between panes |
| `Ctrl+Shift+Z` | Toggle stacked layout for the current pane |
| `Ctrl+Shift+Alt+Z` | Cycle layouts |
| `Ctrl+Shift+T` | New tab |
| `Ctrl+Shift+W` | Close tab |
| `Alt+1..9` | Switch to tab |
| `Ctrl+=` | Increase font size |
| `Ctrl+-` | Decrease font size |
| `Ctrl+Shift+F5` | Reload Kitty config |
| `Ctrl+Shift+S` / `F8` | Open terminal scrollback in Neovim (press `q` to exit) |
| `Ctrl+Shift+Alt+T` | Interactive live theme switcher overlay |
| `Ctrl+Shift+F` | Aesthetic floating FZF file finder overlay |
| `Ctrl+Shift+Alt+G` | Show last command output in a pager |
| `Ctrl+Shift+U` | Pick a URL from terminal output |
| `Ctrl+Shift+E` | Pick a path and open it in Neovim |
| `Ctrl+Shift+A > M/L` | Increase / decrease background opacity |

## KDE Icon Theme

The installer deploys the included **Kaze-dark** icon theme to `~/.local/share/icons/Kaze-dark`. It includes matching headphone artwork for Bluetooth headset devices such as Cosmobuds.

## Theme & Transparency

The same Rosé Pine palette is applied across Kitty, Starship, Zsh/Bash, fzf, Neovim, Helix, tmux, btop, bat, Fastfetch, and OpenCode:

* **OpenCode** uses the terminal-derived `system` theme with a transparent background (`~/.config/opencode/cli.json`), so it follows Kitty's foreground/ANSI palette and opacity.
* **tmux** uses `bg=default` for its status bar, matching the terminal background while accent pills stay colored.
* **btop** runs with truecolor enabled, `theme_background = false`, and the local `rose-pine-glass` palette (`~/.config/btop/themes/rose-pine-glass.theme`).
* **Helix** uses the custom transparent `rose_pine_glass` theme (inheriting official `rose_pine`); **Neovim** uses `rose-pine` with transparent sidebars and floats.
* **bat** uses the official `rose-pine` theme for `cat`/`catp` and pages, matching the shell syntax colors.
* **git/delta** uses the `rose-pine` syntax theme with transparent diff lines and Rosé Pine accents.
* **Fastfetch** cards and gradients use Rosé Pine colors for both wide and compact layouts.

## Shell & CLI Features

* **Interactive Tab Completion (`fzf-tab`)**: Press `Tab` on `cd`, `git`, or flags to open floating fuzzy search popups with live directory and syntax previews.
* **Neovim Scrollback Pager**: Press `Ctrl+Shift+S` to dump terminal history directly into Neovim with full colors, search (`/`), and visual selection (`q` exits).
* **Smart Tab Bar**: Custom Rosé Pine pills use short app/folder names; editor tabs show the current project folder. The bar hides with one tab and appears when you open a second tab.
* **KDE window frame**: Kitty's title-bar buttons and outer corner shape come from KDE/KWin; Kitty can match the Wayland title-bar color to its terminal background, but KDE controls the outer corner radius.
* **Seamless Remote SSH (`kssh`)**: Use `kssh user@host` (or `kitten ssh`) to automatically sync Kitty terminfo and enable clipboard forwarding on remote machines.
* **Smart Fastfetch Dashboard (`ff` / `ffw`)**: Shell launch and `ff` adapt to terminal width (full dashboard with Arch logo at 136 columns, no-logo dashboard from 89 columns, compact cards from 68 columns, or logo-only below that) with semantic usage bars, CPU/GPU temperatures, Wi-Fi, and MPRIS media info. In Zsh, `ffw` opens a live-updating Fastfetch split while keeping keyboard focus in your current shell; Bash uses Fastfetch's live watch mode.
* **Colorful CLI & Repo Tools**: `cat` (`bat -pp`) and `catp` (`bat`) syntax-highlight files, `ls`/`ll`/`la`/`lt` use `eza --icons --git`, `grep`/`diff`/`ip` enable color by default, `grc` colorizes system commands (`df`, `free`, `ps`, `ping`, etc.), `of` runs `onefetch` for git repo summaries, and `lolcat` adds rainbow output.
* **Inline Image & Media Rendering**: Use `icat <image>` or `img <image>` to render high-res images directly in the terminal, or click any image link to preview in an overlay.
* **Workspace Session (`dev`)**: Run `dev` to open a Kitty window from `~/.config/kitty/sessions/dev.session`; edit that file to define your standard tabs, splits, and programs.
* **Extra Kittens**: `kgrep <pattern>` runs ripgrep with clickable links (`kitten hyperlinked_grep`), and `kclip <file>` copies text or images to the system clipboard (`kitten clipboard`).

## Helix Editor (`hx`)

Helix is pre-configured with native **background inheritance** matching Kitty's background, relative line numbers, git gutter diffs, and enhanced ergonomics:

| Shortcut | Action |
| --- | --- |
| `Tab` / `Shift+Tab` | Next / previous buffer tab |
| `Ctrl+S` | Quick save (Normal, Insert, Select modes) |
| `Ctrl+Q` | Quick quit (`:q`) |
| `Esc` | Clear multiple cursors & collapse selection |
| `Space + w` | Save current file |
| `Space + q` | Quit |
| `Space + x` | Close current buffer tab (`:buffer-close`) |
| `Space + f` | Fuzzy file search across project |
| `Space + /` | Global regex search across all files |
| `Space + b` | Interactive open buffer picker |
| `Space + y` / `Space + p` | Copy to / paste from system clipboard |
| `Space + g` | Launch floating **Lazygit** inside Kitty |
| `Space + r` | Reload current buffer from disk |
| `Ctrl+H/J/K/L` | Jump directly between split windows |
| `Alt+J` / `Alt+K` | Move line or selected block down / up |
| `j` / `k` | Move by visual line (smooth on wrapped text) |
| `n` / `N` | Next / previous search match (auto-centered) |
| `Ctrl+/` | Toggle line comment |

* **Inline Diagnostics**: Warnings and errors appear in dim italics directly next to your cursor line.
* **Instant System Clipboard**: `<space>y` copies selection to Wayland clipboard; `<space>p` pastes.
* **Auto-centered Search**: Searching automatically aligns matches in the vertical center of your screen.
* **Smart Tab Bar**: Buffer tabs appear cleanly when 2+ files are open.

## Backups

Restore the latest install backup with `./uninstall.sh --restore-latest`. Any existing files replaced during restore are saved under `~/.config/kitty-setup-restore-snapshots/`. To remove setup files that still match the repository, run `./uninstall.sh` in a terminal and confirm.
