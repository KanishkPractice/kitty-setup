#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════
#  KITTY TERMINAL & MODERN CLI SETUP UNINSTALLER
#  Safe, clean uninstaller that removes only repo-managed configuration files
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
AUTO_YES=false
RESTORE_BACKUP=false

TARGET_HOME="${HOME:?HOME is not set}"
source "$SCRIPT_DIR/shell/install-state.sh"

c_cyan='\033[1;36m'
c_green='\033[1;32m'
c_yellow='\033[1;33m'
c_red='\033[1;31m'
c_bold='\033[1m'
c_reset='\033[0m'

info()    { printf "${c_cyan}◆${c_reset} %b\n" "$*"; }
success() { printf "${c_green}✔${c_reset} %b\n" "$*"; }
warn()    { printf "${c_yellow}▲${c_reset} %b\n" "$*"; }
fail()    { printf "${c_red}✖${c_reset} %b\n" "$*"; }

section() {
    printf "\n${c_bold}${c_cyan}━━━ %s ━━━${c_reset}\n" "$*"
}

restore_backup() {
    section "Restoring From Latest Backup"
    local backup_root="$TARGET_HOME/.config/kitty-setup-backups"
    if [[ ! -d "$backup_root" ]]; then
        warn "No backups found in $backup_root"
        return 0
    fi

    local latest
    latest=$(find "$backup_root" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort | tail -n 1)
    if [[ -z "$latest" ]]; then
        warn "No valid backup directories found."
        return 0
    fi

    local backup_path="$backup_root/$latest"
    local snapshot_root="$TARGET_HOME/.config/kitty-setup-restore-snapshots/$(date +%Y%m%d_%H%M%S_%N)"
    info "Restoring files from: $backup_path"

    while IFS= read -r -d '' src; do
        local rel="${src#"$backup_path"/}"
        local dst="$TARGET_HOME/$rel"
        if [[ -L "$dst" ]]; then
            warn "Keeping existing symlink: $dst"
            continue
        fi
        if [[ -e "$dst" ]]; then
            local snapshot="$snapshot_root/$rel"
            mkdir -p "$(dirname "$snapshot")"
            cp -a -- "$dst" "$snapshot"
        fi
        mkdir -p "$(dirname "$dst")"
        cp -a -- "$src" "$dst"
        success "Restored: $rel"
    done < <(find "$backup_path" -type f -print0)
    info "Files replaced during restore were saved to $snapshot_root."
}

usage() {
    cat <<EOF
${c_bold}Kitty & Modern CLI Suite Uninstaller${c_reset}

${c_bold}Usage:${c_reset} ./uninstall.sh [options]

${c_bold}Options:${c_reset}
  -y, --yes           Auto-confirm uninstall without prompting
  --restore-latest    Restore configurations from the newest backup archive
  -h, --help          Show this help message
EOF
}

# Parse Arguments
for arg in "$@"; do
    case "$arg" in
        -y|--yes) AUTO_YES=true ;;
        --restore-latest) RESTORE_BACKUP=true ;;
        -h|--help) usage; exit 0 ;;
        *) fail "Unknown option: $arg"; usage; exit 2 ;;
    esac
done

main() {
    printf "\n${c_bold}${c_red}╭──────────────────────────────────────────────────────────╮${c_reset}\n"
    printf "${c_bold}${c_red}│         🗑️  KITTY & MODERN CLI SETUP UNINSTALLER         │${c_reset}\n"
    printf "${c_bold}${c_red}╰──────────────────────────────────────────────────────────╯${c_reset}\n\n"

    if (( EUID == 0 )); then
        fail "Run ./uninstall.sh as your normal user."
        exit 1
    fi
    local TARGET_USER
    TARGET_USER=$(id -un)
    info "Target User: ${c_bold}$TARGET_USER${c_reset} | Target Home: ${c_bold}$TARGET_HOME${c_reset}"

    if "$RESTORE_BACKUP"; then
        lock_install_state
        restore_backup
        exit 0
    fi

    if ! "$AUTO_YES"; then
        [[ -t 0 ]] || { fail "Uninstall needs confirmation. Run it in a terminal or pass --yes."; exit 1; }
        printf "\n"
        read -r -p "$(printf "${c_yellow}Remove setup configuration files? [y/N]: ${c_reset}")" confirm
        if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
            info "Uninstallation aborted."
            exit 0
        fi
    fi

    section "Cleaning Managed Configuration Files"

    if [[ ! -d "$STATE_ROOT" ]]; then
        info "No installation record found. Existing files were preserved."
        return
    fi
    lock_install_state
    local record rel dst checksum
    if [[ -d "$STATE_ROOT/files" ]]; then
        while IFS= read -r -d '' record; do
            rel=${record#"$STATE_ROOT/files/"}
            dst="$TARGET_HOME/$rel"
            if [[ -f "$dst" && ! -L "$dst" ]] &&
                [[ "$(realpath -m -- "$dst")" == "$(realpath -- "$TARGET_HOME")/$rel" ]] &&
                checksum=$(sha256sum < "$dst") && [[ "$checksum" == "$(cat "$record")" ]]; then
                rm -- "$dst"
                success "Removed: $rel"
            elif [[ -e "$dst" || -L "$dst" ]]; then
                warn "Preserving modified file or symlink: $rel"
            fi
            rm -- "$record"
        done < <(find "$STATE_ROOT/files" -type f -print0)
        find "$STATE_ROOT/files" -depth -type d -empty -delete
    fi
    if [[ -f "$STATE_ROOT/git-include" ]]; then
        if [[ -f "$TARGET_HOME/.gitconfig" && ! -L "$TARGET_HOME/.gitconfig" ]]; then
            git config --file "$TARGET_HOME/.gitconfig" --fixed-value --unset-all include.path '~/.config/git/kitty-setup.gitconfig' || [[ $? == 5 ]]
        fi
        rm -- "$STATE_ROOT/git-include"
    fi

    printf "\n${c_bold}${c_green}✨ Uninstallation complete. User-created files were kept untouched.${c_reset}\n\n"
}

main "$@"
