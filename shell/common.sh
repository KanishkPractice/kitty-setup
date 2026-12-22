# Shared interactive aliases and Fastfetch layout selection for Bash and Zsh.
# This file is installed at ~/.config/kitty-setup/shell/common.sh.

# Fedora calls this executable fdfind.
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
    alias fd='fdfind'
fi

if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -lh --icons --group-directories-first --git'
    alias la='eza -lah --icons --group-directories-first --git'
    alias lt='eza --tree --level=2 --icons'
    alias lta='eza --tree --level=3 --icons -a'
else
    alias ll='ls -lah --color=auto'
    alias la='ls -A --color=auto'
fi

alias ..='cd ..'
alias ...='cd ../..'
alias cls='clear'
alias path='echo $PATH | tr ":" "\n"'

if command -v bat >/dev/null 2>&1; then
    alias cat='bat -pp'
    alias catp='bat'
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT='-c'
fi

alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
command -v onefetch >/dev/null 2>&1 && alias of='onefetch'

if command -v nvim >/dev/null 2>&1; then
    alias v='nvim'
    alias vim='nvim'
    export EDITOR='nvim'
    export VISUAL='nvim'
fi

alias fastfetch='command fastfetch'

_kitty_setup_fastfetch() {
    if [ "$#" -gt 0 ]; then
        command fastfetch "$@"
        return
    fi

    local _kitty_setup_cols _kitty_setup_ff_cmd _kitty_setup_ff_output _kitty_setup_ff_line
    _kitty_setup_cols=$(stty size 2>/dev/null | awk '{print $2}')
    [ -n "$_kitty_setup_cols" ] || _kitty_setup_cols=$(tput cols 2>/dev/null)
    case "$_kitty_setup_cols" in
        ''|*[!0-9]*) _kitty_setup_cols=${COLUMNS:-0} ;;
    esac
    case "$_kitty_setup_cols" in
        ''|*[!0-9]*) _kitty_setup_cols=0 ;;
    esac

    if [ "$_kitty_setup_cols" -ge 138 ]; then
        _kitty_setup_ff_cmd='fastfetch'
    elif [ "$_kitty_setup_cols" -ge 89 ]; then
        _kitty_setup_ff_cmd='fastfetch --logo none'
    elif [ "$_kitty_setup_cols" -ge 68 ]; then
        _kitty_setup_ff_cmd='fastfetch --config "$HOME/.config/fastfetch/config-compact.jsonc"'
    else
        _kitty_setup_ff_cmd='fastfetch --config "$HOME/.config/fastfetch/config-minimal.jsonc"'
    fi

    if command -v script >/dev/null 2>&1; then
        _kitty_setup_ff_output=$(script -qefc "$_kitty_setup_ff_cmd" /dev/null 2>/dev/null)
        while IFS= read -r _kitty_setup_ff_line; do
            printf '%s\n' "$_kitty_setup_ff_line"
            sleep 0.01
        done <<EOF
$_kitty_setup_ff_output
EOF
    else
        case "$_kitty_setup_cols" in
            '') command fastfetch ;;
            *)
                if [ "$_kitty_setup_cols" -ge 138 ]; then
                    command fastfetch
                elif [ "$_kitty_setup_cols" -ge 89 ]; then
                    command fastfetch --logo none
                elif [ "$_kitty_setup_cols" -ge 68 ]; then
                    command fastfetch --config "$HOME/.config/fastfetch/config-compact.jsonc"
                else
                    command fastfetch --config "$HOME/.config/fastfetch/config-minimal.jsonc"
                fi
                ;;
        esac
    fi
}

alias ff='_kitty_setup_fastfetch'

if [ "${TERM:-}" = 'xterm-kitty' ] || [ -n "${KITTY_PID:-}" ]; then
    alias icat='kitten icat'
    alias img='kitten icat --align=left'
    alias imgfit='kitten icat --place=80x24@0x0'
    alias kssh='kitten ssh'
    alias kdiff='kitten diff'
    alias ktheme='kitten themes'
    alias themes='kitten themes'
    alias kunicode='kitten unicode_input'
    alias kshow='kitten show_key'
    alias kgrep='kitten hyperlinked_grep'
    alias kclip='kitten clipboard'
    alias dev='kitty --session ~/.config/kitty/sessions/dev.session >/dev/null 2>&1 &'
fi

alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate --all'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'

alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dc='docker compose'

if command -v kubectl >/dev/null 2>&1; then
    alias k='kubectl'
    alias kgp='kubectl get pods'
    alias kgs='kubectl get svc'
    alias kdp='kubectl describe pod'
    alias kl='kubectl logs -f'
fi

alias sc='sudo systemctl'
alias scs='systemctl status'
alias scu='systemctl --user'
alias jc='journalctl -xe'
alias cmatrix='cmatrix -C green'
