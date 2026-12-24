# Shared by the installer and uninstaller. Keep ownership records across reinstalls.
STATE_ROOT="$TARGET_HOME/.local/state/kitty-setup"

lock_install_state() {
    mkdir -p -- "$STATE_ROOT"
    exec 8>"$STATE_ROOT/lock"
    flock -x 8
}
