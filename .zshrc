# ~/.zshrc
# Zsh Configuration — Rosé Pine Theme & Modern CLI Integration

# Force terminal colors even when the desktop session exports NO_COLOR=1.
unset NO_COLOR

# ── 1. HISTORY SETTINGS ──────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_DUPS SHARE_HISTORY APPEND_HISTORY INC_APPEND_HISTORY

# ── 2. SHELL OPTIONS ─────────────────────────────────────────
setopt AUTO_CD              # Type directory name to cd into it
setopt INTERACTIVE_COMMENTS # Allow inline #comments in shell
unsetopt BEEP

# ── 3. COLORS & EXPORTS (Rosé Pine) ───────────────
autoload -U colors && colors

# LS_COLORS categorized styling (Rosé Pine)
c_dir="1;38;2;196;167;231"      # bold iris — directories
c_exec="1;38;2;156;207;216"      # bold foam — executables
c_link="1;38;2;235;188;186"      # bold rose — symlinks
c_image="38;2;196;167;231"      # iris — images
c_video="38;2;235;188;186"      # rose — video
c_audio="38;2;246;193;119"      # gold — audio
c_doc="38;2;235;111;146"      # love — documents
c_archive="1;38;2;196;167;231"      # bold iris — archives
c_code="38;2;156;207;216"      # foam — source code
c_config="38;2;156;207;216"      # foam — config/data
c_lock="38;2;110;106;134"      # muted — lockfiles
c_build="38;2;196;167;231"      # iris — build artifacts

_ls_colors="di=${c_dir}:ex=${c_exec}:ln=${c_link}"
_ls_colors+=":*.jpg=${c_image}:*.jpeg=${c_image}:*.png=${c_image}:*.gif=${c_image}:*.bmp=${c_image}:*.svg=${c_image}:*.webp=${c_image}:*.ico=${c_image}:*.tiff=${c_image}"
_ls_colors+=":*.mp4=${c_video}:*.mkv=${c_video}:*.avi=${c_video}:*.mov=${c_video}:*.webm=${c_video}:*.flv=${c_video}:*.wmv=${c_video}"
_ls_colors+=":*.mp3=${c_audio}:*.flac=${c_audio}:*.wav=${c_audio}:*.ogg=${c_audio}:*.m4a=${c_audio}:*.aac=${c_audio}:*.opus=${c_audio}"
_ls_colors+=":*.pdf=${c_doc}:*.doc=${c_doc}:*.docx=${c_doc}:*.odt=${c_doc}:*.ppt=${c_doc}:*.pptx=${c_doc}:*.xls=${c_doc}:*.xlsx=${c_doc}:*.epub=${c_doc}:*.txt=${c_doc}:*.md=${c_doc}"
_ls_colors+=":*.tar=${c_archive}:*.gz=${c_archive}:*.zip=${c_archive}:*.7z=${c_archive}:*.rar=${c_archive}:*.bz2=${c_archive}:*.xz=${c_archive}:*.zst=${c_archive}:*.tgz=${c_archive}"
_ls_colors+=":*.py=${c_code}:*.js=${c_code}:*.ts=${c_code}:*.jsx=${c_code}:*.tsx=${c_code}:*.c=${c_code}:*.h=${c_code}:*.cpp=${c_code}:*.hpp=${c_code}:*.rs=${c_code}:*.go=${c_code}:*.java=${c_code}:*.rb=${c_code}:*.php=${c_code}:*.lua=${c_code}:*.sh=${c_code}:*.zsh=${c_code}:*.sql=${c_code}:*.html=${c_code}:*.css=${c_code}:*.scss=${c_code}"
_ls_colors+=":*.json=${c_config}:*.yaml=${c_config}:*.yml=${c_config}:*.toml=${c_config}:*.ini=${c_config}:*.conf=${c_config}:*.xml=${c_config}:*.csv=${c_config}:*.env=${c_config}:Dockerfile=${c_config}:Containerfile=${c_config}"
_ls_colors+=":*.lock=${c_lock}:package-lock.json=${c_lock}:yarn.lock=${c_lock}:Cargo.lock=${c_lock}"
_ls_colors+=":*.o=${c_build}:*.so=${c_build}:*.dylib=${c_build}:*.dll=${c_build}:*.exe=${c_build}:*.out=${c_build}:*.class=${c_build}"
export LS_COLORS="$_ls_colors"
unset _ls_colors

# Eza colors configuration (Rosé Pine)
export EZA_COLORS="da=38;2;110;106;134:ur=38;2;235;111;146:uw=38;2;246;193;119:ux=1;38;2;156;207;216:ue=1;38;2;156;207;216:gr=38;2;196;167;231:gw=38;2;246;193;119:gx=38;2;156;207;216:tr=38;2;196;167;231:tw=38;2;246;193;119:tx=38;2;156;207;216:sn=38;2;156;207;216:sb=38;2;196;167;231:df=38;2;196;167;231:ds=1;38;2;196;167;231"

# Bat (modern cat) & Pager theme — Rosé Pine theme deployed in ~/.config/bat
export BAT_THEME="rose-pine"
export BAT_PAGER="less -RF"

# Colored man pages via less termcap — Rosé Pine palette
export LESS_TERMCAP_mb=$'\e[1;38;2;235;111;146m'        # begin blinking    → love
export LESS_TERMCAP_md=$'\e[1;38;2;156;207;216m'        # begin bold        → foam
export LESS_TERMCAP_me=$'\e[0m'                         # end mode
export LESS_TERMCAP_se=$'\e[0m'                         # end standout-mode
export LESS_TERMCAP_so=$'\e[38;2;25;23;36;48;2;196;167;231m' # standout bar   → iris bg
export LESS_TERMCAP_ue=$'\e[0m'                         # end underline
export LESS_TERMCAP_us=$'\e[4;38;2;235;188;186m'        # underline         → rose

# ── 4. COMPLETION SYSTEM (FAST CACHED & CASE-INSENSITIVE) ───
# Extra completions for common tools (docker, cargo, nix, etc.)
[ -d ~/.zsh/zsh-completions/src ] && fpath=(~/.zsh/zsh-completions/src $fpath)
[ -d /usr/share/zsh/site-functions ] && fpath=(/usr/share/zsh/site-functions $fpath)

autoload -Uz compinit
# Check dump file age once a day to keep shell startup fast
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.m+1) ]]; then
  compinit
else
  compinit -C
fi

# Enable menu selection
zstyle ':completion:*' menu select

# Case-insensitive (all), partial-word, and substring completion
# e.g., 'cd doc' matches 'Documents', 'cd down' matches 'Downloads'
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Automatic directory correction & case tolerance for cd
setopt CORRECT
setopt CDABLE_VARS
setopt AUTO_CD

# Case-insensitive cd helper fallback for Linux case-sensitive filesystems
cd() {
    if [[ "$#" -eq 0 ]]; then
        builtin cd
        return
    fi
    if [[ "$#" -gt 1 || "$1" == -* ]]; then
        builtin cd "$@"
        return
    fi
    if builtin cd -- "$1" 2>/dev/null; then
        return 0
    fi
    # Case-insensitive fallback for single-segment relative directory names
    if [[ "$1" != */* ]]; then
        local match
        match=$(find . -maxdepth 1 -type d -iname "$1" 2>/dev/null | head -n 1)
        if [[ -n "$match" ]]; then
            builtin cd -- "$match"
            return
        fi
    fi
    builtin cd -- "$1"
}



# ── 5. KEYBINDINGS & HISTORY SEARCH ──────────────────────────
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^P"   up-line-or-beginning-search
bindkey "^N"   down-line-or-beginning-search

# Word & Line Navigation
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word
bindkey "^[f"      forward-word
bindkey "^[b"      backward-word
bindkey "^[[H"     beginning-of-line
bindkey "^[[F"     end-of-line
bindkey "^?"       backward-delete-char

# ── 6. FZF & ZOXIDE INTEGRATION ──────────────────────────────
# fzf keybindings & popup styling (built-in generator or fallback)
if command -v fzf >/dev/null 2>&1; then
    if fzf --zsh >/dev/null 2>&1; then
        source <(fzf --zsh)
    else
        for _fzf_kb in \
            /usr/share/fzf/shell/key-bindings.zsh \
            /usr/share/fzf/key-bindings.zsh \
            /usr/share/doc/fzf/examples/key-bindings.zsh \
            /etc/profile.d/fzf-key-bindings.zsh \
            "$HOME/.fzf.zsh"; do
            if [ -f "$_fzf_kb" ]; then
                source "$_fzf_kb"
                break
            fi
        done
        unset _fzf_kb

        for _fzf_comp in \
            /usr/share/fzf/shell/completion.zsh \
            /usr/share/fzf/completion.zsh \
            /usr/share/doc/fzf/examples/completion.zsh \
            /etc/profile.d/fzf-completion.zsh; do
            if [ -f "$_fzf_comp" ]; then
                source "$_fzf_comp"
                break
            fi
        done
        unset _fzf_comp
    fi
fi

export FZF_DEFAULT_OPTS="\
  --height 50% --layout=reverse --border=rounded \
  --margin=1,4% --padding=1,2 \
  --prompt='   ' --pointer='󰅂 ' --marker='󰄲 ' \
  --color=fg:#e0def4,bg:-1,hl:#f6c177 \
  --color=fg+:#e0def4,bg+:#403d52,hl+:#9ccfd8 \
  --color=info:#9ccfd8,prompt:#9ccfd8,pointer:#c4a7e7 \
  --color=marker:#9ccfd8,spinner:#ebbcba,header:#c4a7e7,border:#c4a7e7 \
  --color=query:#e0def4"
export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || eza --tree --level=2 --icons {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons {}'"

# zoxide initialization
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# ── 7. AUTOSUGGESTIONS & SYNTAX HIGHLIGHTING ─────────────────
for _p in ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh \
          /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh; do
    if [ -f "$_p" ]; then
        source "$_p"
        break
    fi
done
unset _p
# High visibility suggestion preview (Subtext contrast on pitch-black)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6e6a86,italic"



# Remind you when an alias exists for a command you just typed
# `source` is a shell builtin commonly used with a config path, so don't
# suggest replacing it with an alias (for example, `source ~/.zshrc`).
typeset -ga YSU_IGNORED_ALIASES
YSU_IGNORED_ALIASES+=(source)
for _p in ~/.zsh/zsh-you-should-use/you-should-use.plugin.zsh \
          /usr/share/zsh/plugins/zsh-you-should-use/you-should-use.plugin.zsh; do
    if [ -f "$_p" ]; then
        source "$_p"
        break
    fi
done
unset _p

# fzf-tab (Floating interactive tab-completion popups with previews)
for _p in ~/.zsh/fzf-tab/fzf-tab.plugin.zsh \
          /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh; do
    if [ -f "$_p" ]; then
        source "$_p"
        zstyle ':completion:*:git-checkout:*' sort false
        zstyle ':completion:*:descriptions' format '%F{#c4a7e7}[%d]%f'
        zstyle ':completion:*:messages' format '%F{#ebbcba}%d%f'
        zstyle ':completion:*:warnings' format '%F{#eb6f92}No matches for: %d%f'
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always $realpath 2>/dev/null'
        zstyle ':fzf-tab:*' switch-group '<' '>'
        zstyle ':fzf-tab:*' fzf-flags --color=fg:#e0def4,bg:-1,hl:#f6c177,fg+:#e0def4,bg+:#403d52,hl+:#9ccfd8,pointer:#c4a7e7,prompt:#9ccfd8,border:#c4a7e7
        break
    fi
done
unset _p

# Syntax highlighting (MUST be sourced last among plugins)
for _p in ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
          /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    if [ -f "$_p" ]; then
        source "$_p"
        break
    fi
done
unset _p

# ── High-Contrast Syntax Highlight Styles (Rosé Pine on Transparent) ──
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#e0def4'                         # Text — base text
ZSH_HIGHLIGHT_STYLES[command]='fg=#9ccfd8,bold'                    # Foam — valid commands
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#9ccfd8,bold'                    # Foam — builtins (cd, echo)
ZSH_HIGHLIGHT_STYLES[alias]='fg=#ebbcba,bold'                      # Rose — aliases
ZSH_HIGHLIGHT_STYLES[function]='fg=#c4a7e7,bold'                   # Iris — functions
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#c4a7e7,bold'                 # Iris — sudo, env, exec
ZSH_HIGHLIGHT_STYLES[path]='fg=#c4a7e7,bold,underline'             # Iris underline — valid paths
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#f6c177'                     # Gold — partial paths
ZSH_HIGHLIGHT_STYLES[path_approx]='fg=#f6c177,italic'              # Gold italic — approximate paths
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#f6c177'          # Gold — strings
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#f6c177'          # Gold — strings
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#f6c177,bold'     # Gold — $'...' vars
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#ebbcba'   # Rose — $var inside "strings"
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#c4a7e7'            # Iris — `substitutions`
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#f6c177,bold'       # Gold — flags (-la, -v)
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#f6c177,bold'       # Gold — flags (--help, --all)
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#eb6f92,bold'              # Love — unrecognized / typos
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#c4a7e7,bold'              # Iris — if/for/while
ZSH_HIGHLIGHT_STYLES[assign]='fg=#9ccfd8'                          # Foam — VAR=val
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#eb6f92,bold'           # Love — ; | && ||
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#eb6f92,bold'                # Love — > >> < |
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#eb6f92,bold'                   # Love — * ? globs
ZSH_HIGHLIGHT_STYLES[comment]='fg=#6e6a86,italic'                  # Muted — # comments
ZSH_HIGHLIGHT_STYLES[named-fd]='fg=#9ccfd8'                        # Foam — file descriptors
ZSH_HIGHLIGHT_STYLES[numeric-fd]='fg=#9ccfd8'                      # Foam — numeric fds
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#e0def4'                            # Text — command arguments

# History substring search (source AFTER syntax highlighting)
for _p in ~/.zsh/zsh-history-substring-search/zsh-history-substring-search.zsh \
          /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh; do
    if [ -f "$_p" ]; then
        source "$_p"
        break
    fi
done
unset _p
if type history-substring-search-up &>/dev/null; then
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
fi

# ── 8. STARSHIP PROMPT ───────────────────────────────────────
if [[ "$TERM" != "dumb" ]] && command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# ── 9. ALIASES & CUTTING-EDGE CLI TOOLS ──────────────────────

# Fedora packages fd-find as fdfind; provide the common fd command name.
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
    alias fd='fdfind'
fi

# Modern file listing with eza (fallback to ls)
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

# Navigation & File Management
alias ..='cd ..'
alias ...='cd ../..'
alias reload='source ~/.zshrc'
alias cls='clear'
alias path='echo $PATH | tr ":" "\n"'

# bat (Modern cat replacement & syntax-highlighted man pager)
if command -v bat >/dev/null 2>&1; then
    alias cat='bat -pp'
    alias catp='bat'
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT="-c"
fi

# Colorful CLI defaults & optional tools (grc, onefetch)
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
[[ -s /etc/grc.zsh ]] && source /etc/grc.zsh
# Keep GRC's Docker coloring while avoiding its blue background on container names.
if (( $+commands[docker] && $+commands[grc] )); then
    docker() {
        if [[ "${1-}" == ps && -r "$HOME/.config/grc/conf.dockerps" ]]; then
            grc --colour=auto --config "$HOME/.config/grc/conf.dockerps" "${commands[docker]}" "$@"
        else
            grc --colour=auto "${commands[docker]}" "$@"
        fi
    }
fi
command -v onefetch >/dev/null 2>&1 && alias of='onefetch'

# Editor
if command -v nvim >/dev/null 2>&1; then
    alias v='nvim'
    alias vim='nvim'
    export EDITOR='nvim'
    export VISUAL='nvim'
fi

alias fastfetch='command fastfetch'

# Kitty terminal features (image protocol, SSH, themes, diff, unicode)
if [[ "$TERM" == "xterm-kitty" || -n "$KITTY_PID" ]]; then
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
    alias dev='kitty --session ~/.config/kitty/sessions/dev.session &>/dev/null &'
fi

# Fastfetch
_ff_smart() {
    if (( $# > 0 )); then
        command fastfetch "$@"
        return
    fi
    local _cols _cmd
    _cols=$(stty size 2>/dev/null | awk '{print $2}')
    [[ -z "$_cols" ]] && _cols=$(tput cols 2>/dev/null)
    if [[ -z "$_cols" ]] || (( _cols <= 0 )); then
        _cols=${COLUMNS:-0}
    fi
    # The full layout is 104 columns plus the 39-column logo and 15 columns
    # of logo padding. Keep it logo-free until the complete 158-column layout fits.
    if (( _cols >= 158 )); then
        _cmd="fastfetch"
    elif (( _cols >= 105 )); then
        _cmd="fastfetch --logo none"
    elif (( _cols >= 68 )); then
        _cmd="fastfetch --config $HOME/.config/fastfetch/config-compact.jsonc"
    else
        _cmd="fastfetch --config $HOME/.config/fastfetch/config-minimal.jsonc"
    fi
    if command -v script >/dev/null 2>&1; then
        local _out _line
        _out=$(script -qefc "$_cmd" /dev/null 2>/dev/null)
        while IFS= read -r _line; do
            printf '%s\n' "$_line"
            sleep 0.01
        done <<< "$_out"
    else
        eval "command $_cmd"
    fi
}
alias ff='_ff_smart'
ffw() {
    local _ff_bin
    _ff_bin=$(whence -p fastfetch 2>/dev/null) || return 127
    if [[ -n "${KITTY_LISTEN_ON:-}" ]] && command -v kitten >/dev/null 2>&1; then
        kitten @ launch --type=window --location=vsplit --keep-focus \
            --title "Fastfetch animation" --cwd=current \
            "$_ff_bin" --dynamic-interval 100 "$@" >/dev/null
    else
        # Fallback for terminals without Kitty remote control.
        "$_ff_bin" --dynamic-interval 100 "$@"
    fi
}

# cmatrix — force green color to match kitty palette
alias cmatrix='cmatrix -C green'


alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate --all'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'

# Docker
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dc='docker compose'

# Kubectl
if command -v kubectl >/dev/null 2>&1; then
    alias k='kubectl'
    alias kgp='kubectl get pods'
    alias kgs='kubectl get svc'
    alias kdp='kubectl describe pod'
    alias kl='kubectl logs -f'
fi

# Systemd & Journalctl
alias sc='sudo systemctl'
alias scs='systemctl status'
alias scu='systemctl --user'
alias jc='journalctl -xe'

# ── 10. INTERACTIVE COMMAND SEARCH & INSTALL HELPERS ─────────

# Search all aliases, functions, cheatsheets, and CLI tools with rich visual preview panel
search-cmds() {
    local query="${1:-}"
    local selected
    selected=$(
        {
            # Git category
            printf "%-12s | %-16s | %s\n" "Git" "gs" "git status — Check modified and untracked files"
            printf "%-12s | %-16s | %s\n" "Git" "ga" "git add — Stage changes for commit"
            printf "%-12s | %-16s | %s\n" "Git" "gc" "git commit — Record changes to repository"
            printf "%-12s | %-16s | %s\n" "Git" "gp" "git push — Push commits to remote repo"
            printf "%-12s | %-16s | %s\n" "Git" "gl" "git log --graph --oneline — Visual commit history tree"
            printf "%-12s | %-16s | %s\n" "Git" "gd" "git diff — Inspect unstaged code differences"
            printf "%-12s | %-16s | %s\n" "Git" "gco" "git checkout / switch branch"
            printf "%-12s | %-16s | %s\n" "Git" "gb" "git branch — List or manage branches"

            # File & Navigation category
            printf "%-12s | %-16s | %s\n" "Files" "ls / ll / la" "eza / ls — Modern file listing with icons & permissions"
            printf "%-12s | %-16s | %s\n" "Files" "lt / lta" "eza --tree — Show directory hierarchy tree view"
            printf "%-12s | %-16s | %s\n" "Files" "catp <file>" "bat — View file contents with syntax highlighting"
            printf "%-12s | %-16s | %s\n" "Files" "z <folder>" "zoxide — Jump instantly to any directory by frecency"
            printf "%-12s | %-16s | %s\n" "Files" ".." "cd .. — Move up one directory level"
            printf "%-12s | %-16s | %s\n" "Files" "..." "cd ../.. — Move up two directory levels"
            printf "%-12s | %-16s | %s\n" "Files" "cls" "clear — Clear terminal screen"
            printf "%-12s | %-16s | %s\n" "Files" "reload" "source ~/.zshrc — Reload shell configuration"
            printf "%-12s | %-16s | %s\n" "Files" "path" "Print system PATH formatted on separate lines"

            # Search & Discovery category
            printf "%-12s | %-16s | %s\n" "Search" "rg <query>" "ripgrep — Ultra-fast regex search across files"
            printf "%-12s | %-16s | %s\n" "Search" "fd <name>" "fd — Fast, case-insensitive file/folder finder"
            printf "%-12s | %-16s | %s\n" "Search" "fzf" "fzf — Fuzzy finder (Ctrl+T for files, Ctrl+R for history)"
            printf "%-12s | %-16s | %s\n" "Search" "tldr <cmd>" "tealdeer — Practical command cheat sheet with examples"
            printf "%-12s | %-16s | %s\n" "Search" "apropos <word>" "Search manual page descriptions for keywords"

            # Docker category
            printf "%-12s | %-16s | %s\n" "Docker" "dps" "docker ps — List running containers"
            printf "%-12s | %-16s | %s\n" "Docker" "dpsa" "docker ps -a — List all containers"
            printf "%-12s | %-16s | %s\n" "Docker" "di" "docker images — List local container images"
            printf "%-12s | %-16s | %s\n" "Docker" "dex <c> sh" "docker exec -it — Open interactive shell in container"
            printf "%-12s | %-16s | %s\n" "Docker" "dlog <c>" "docker logs -f — Stream container log output"
            printf "%-12s | %-16s | %s\n" "Docker" "dc" "docker compose — Multi-container Docker management"

            # Kubernetes category
            printf "%-12s | %-16s | %s\n" "Kubernetes" "k" "kubectl — Kubernetes CLI client"
            printf "%-12s | %-16s | %s\n" "Kubernetes" "kgp" "kubectl get pods — List running pods"
            printf "%-12s | %-16s | %s\n" "Kubernetes" "kgs" "kubectl get svc — List cluster services"
            printf "%-12s | %-16s | %s\n" "Kubernetes" "kdp <pod>" "kubectl describe pod — Show detailed pod health"
            printf "%-12s | %-16s | %s\n" "Kubernetes" "kl <pod>" "kubectl logs -f — Stream pod logs"

            # System category
            printf "%-12s | %-16s | %s\n" "System" "btop" "btop — Interactive CPU, GPU, memory, disk & process monitor"
            printf "%-12s | %-16s | %s\n" "System" "sc <svc>" "sudo systemctl — Manage systemd system services"
            printf "%-12s | %-16s | %s\n" "System" "scs <svc>" "systemctl status — Check service status"
            printf "%-12s | %-16s | %s\n" "System" "scu <svc>" "systemctl --user — Manage user-level services"
            printf "%-12s | %-16s | %s\n" "System" "jc" "journalctl -xe — View system logs with explanations"
            printf "%-12s | %-16s | %s\n" "System" "install-tools" "install-tools — Audit and install modern CLI suite (pacman/dnf)"

            # Kitty shortcuts
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+Enter" "Kitty: Split window horizontally"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+-" "Kitty: Split window vertically"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+H/J/K/L" "Kitty: Navigate window panes (vim-style)"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+Z" "Kitty: Zoom/Maximize current pane (toggle stack)"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+T" "Kitty: Open new tab in current working directory"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+W" "Kitty: Close active tab"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Ctrl+Shift+P > F" "Kitty: Hint picker to select and copy file paths"
            printf "%-12s | %-16s | %s\n" "Kitty UI" "Alt+S" "Shell: Open interactive Command Search & Cheat Sheet"

            # Other custom user aliases
            alias | while read -r line; do
                local aname="${line%%=*}"
                local aval="${line#*=}"
                printf "%-12s | %-16s | alias %s\n" "Custom Alias" "$aname" "$aval"
            done
        } | sort -u | fzf \
            --query="$query" \
            --delimiter=' \| ' \
            --with-nth=1,2,3 \
            --header="📂 [CATEGORY]       COMMAND / SHORTCUT | DESCRIPTION (Enter to Paste, Esc to Exit)" \
            --prompt="🔎 Search > " \
            --preview='echo -e "\033[1;36mCategory:\033[0m {1}\n\033[1;32mCommand:\033[0m  {2}\n\033[1;33mDetail:\033[0m   {3}\n\n\033[1;35mQuick Example / Help:\033[0m\n$(tldr {2} 2>/dev/null || which {2} 2>/dev/null || echo "Shell builtin / alias: {2}")"' \
            --preview-window=right:48%:wrap
    )

    if [[ -n "$selected" ]]; then
        local cmd
        cmd=$(echo "$selected" | awk -F ' \\| ' '{print $2}' | awk '{print $1}')
        # If it is a shortcut like Ctrl+Shift, do not execute
        if [[ "$cmd" =~ "Ctrl\+" || "$cmd" =~ "Alt\+" ]]; then
            echo -e "\n\033[1;36mKitty Shortcut:\033[0m $selected"
        else
            print -z "$cmd"
        fi
    fi
}
search-cmds-widget() {
    search-cmds
    zle redisplay
}
zle -N search-cmds-widget
bindkey "^[s" search-cmds-widget   # Alt+S shortcut
bindkey "^[S" search-cmds-widget

alias scmd='search-cmds'
alias help-cmds='search-cmds'

# Inspect and install missing cutting-edge tools
install-tools() {
    local -A tool_packages=(
        ["kitty"]="kitty (GPU terminal emulator)"
        ["nvim"]="neovim (Modern IDE / editor)"
        ["zsh"]="zsh (Z shell)"
        ["eza"]="eza (Modern ls with icons)"
        ["bat"]="bat (Cat with syntax highlighting)"
        ["rg"]="ripgrep (Ultra-fast code search)"
        ["fd"]="fd (Fast user-friendly find)"
        ["fzf"]="fzf (Fuzzy finder)"
        ["zoxide"]="zoxide (Smart cd jump directory)"
        ["btop"]="btop (System resource monitor)"
        ["tldr"]="tealdeer (Fast tldr cheat sheets)"
        ["delta"]="git-delta (Syntax highlighted git diff)"
        ["cmatrix"]="cmatrix (Matrix falling code animation)"
        ["cbonsai"]="cbonsai (Animated bonsai growth)"
        ["fc-cache"]="fontconfig (Font management)"
        ["git"]="git (Version control)"
        ["curl"]="curl (HTTP transfer tool)"
        ["fastfetch"]="fastfetch (System information)"
        ["tmux"]="tmux (Terminal multiplexer)"
        ["lazygit"]="lazygit (Git TUI)"
        ["grc"]="grc (Generic CLI output colouriser)"
        ["onefetch"]="onefetch (Git repository summary)"
        ["lolcat"]="lolcat (Rainbow text output)"
    )

    echo -e "\033[1;36m━━ Modern CLI Tools Status ━━\033[0m"
    local -a missing=()
    for cmd in ${(k)tool_packages}; do
        if command -v "$cmd" >/dev/null 2>&1; then
            printf " \033[32m✓\033[0m %-10s : %s\n" "$cmd" "${tool_packages[$cmd]}"
        else
            printf " \033[31m✗\033[0m %-10s : %s \033[33m(missing)\033[0m\n" "$cmd" "${tool_packages[$cmd]}"
            missing+=("$cmd")
        fi
    done

    # Check starship separately
    if command -v starship >/dev/null 2>&1; then
        printf " \033[32m✓\033[0m %-10s : %s\n" "starship" "Starship prompt"
    else
        printf " \033[31m✗\033[0m %-10s : %s \033[33m(missing)\033[0m\n" "starship" "Starship prompt"
        missing+=("starship")
    fi

    echo ""
    if ((${#missing[@]} == 0)); then
        echo -e "\033[1;32mAll cutting-edge tools are installed and ready!\033[0m"
        return 0
    fi

    # Detect package manager (pacman or dnf)
    local pm=""
    if command -v pacman >/dev/null 2>&1 && command -v dnf >/dev/null 2>&1; then
        local os_id=""
        [[ -f /etc/os-release ]] && os_id="$(. /etc/os-release 2>/dev/null && echo "${ID_LIKE:-$ID}")"
        if [[ "$os_id" =~ (arch|manjaro|endeavouros) ]]; then
            pm="pacman"
        elif [[ "$os_id" =~ (fedora|rhel|centos) ]]; then
            pm="dnf"
        else
            echo -e "\033[1;33mBoth pacman and dnf are available.\033[0m"
            printf "Select package manager (1: pacman, 2: dnf) [1]: "
            read -r pm_choice
            [[ "$pm_choice" == "2" || "$pm_choice" =~ ^[Dd]nf ]] && pm="dnf" || pm="pacman"
        fi
    elif command -v pacman >/dev/null 2>&1; then
        pm="pacman"
    elif command -v dnf >/dev/null 2>&1; then
        pm="dnf"
    fi

    if [[ "$pm" == "pacman" ]]; then
        local -a pkgs_to_install=()
        local need_aur_cbonsai=false
        for m in "${missing[@]}"; do
            case "$m" in
                nvim) pkgs_to_install+=("neovim") ;;
                rg) pkgs_to_install+=("ripgrep") ;;
                fd) pkgs_to_install+=("fd") ;;
                tldr) pkgs_to_install+=("tealdeer") ;;
                delta) pkgs_to_install+=("git-delta") ;;
                fc-cache|fontconfig) pkgs_to_install+=("fontconfig") ;;
                cbonsai) need_aur_cbonsai=true ;;
                starship) pkgs_to_install+=("starship") ;;
                *) pkgs_to_install+=("$m") ;;
            esac
        done

        echo -e "\033[1;33mDetected package manager:\033[0m pacman (Arch Linux)"
        if ((${#pkgs_to_install[@]} > 0)); then
            echo -e "Missing package(s): \033[1m${pkgs_to_install[*]}\033[0m"
            printf '\033[1;33mInstall missing package(s) via sudo pacman? [y/N]: \033[0m'
            read -r confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                echo -e "\033[1;36mExecuting: sudo pacman -S --needed ${pkgs_to_install[*]}\033[0m"
                sudo pacman -S --needed "${pkgs_to_install[@]}"
            else
                echo -e "\033[0;33mSkipped. You can manually install with:\033[0m"
                echo -e "  sudo pacman -S --needed ${pkgs_to_install[*]}"
            fi
        fi

        if "$need_aur_cbonsai"; then
            echo ""
            echo -e "\033[1;33mcbonsai is available from the AUR.\033[0m"
            if command -v yay >/dev/null 2>&1; then
                printf '\033[1;33mInstall cbonsai from AUR via yay? [y/N]: \033[0m'
                read -r confirm_aur
                if [[ "$confirm_aur" =~ ^[Yy]$ ]]; then
                    yay -S --needed cbonsai
                fi
            elif command -v paru >/dev/null 2>&1; then
                printf '\033[1;33mInstall cbonsai from AUR via paru? [y/N]: \033[0m'
                read -r confirm_aur
                if [[ "$confirm_aur" =~ ^[Yy]$ ]]; then
                    paru -S --needed cbonsai
                fi
            else
                echo -e "  Install an AUR helper (yay/paru) or build cbonsai manually."
            fi
        fi
    elif [[ "$pm" == "dnf" ]]; then
        local -a pkgs_to_install=()
        local need_copr_lazygit=false
        local need_starship_sh=false
        for m in "${missing[@]}"; do
            case "$m" in
                nvim) pkgs_to_install+=("neovim") ;;
                rg) pkgs_to_install+=("ripgrep") ;;
                fd) pkgs_to_install+=("fd-find") ;;
                tldr) pkgs_to_install+=("tealdeer") ;;
                delta) pkgs_to_install+=("git-delta") ;;
                fc-cache|fontconfig) pkgs_to_install+=("fontconfig") ;;
                cbonsai) pkgs_to_install+=("cbonsai") ;;
                lazygit) need_copr_lazygit=true ;;
                starship) need_starship_sh=true ;;
                *) pkgs_to_install+=("$m") ;;
            esac
        done

        echo -e "\033[1;33mDetected package manager:\033[0m dnf (Fedora)"
        if ((${#pkgs_to_install[@]} > 0)); then
            echo -e "Missing package(s): \033[1m${pkgs_to_install[*]}\033[0m"
            printf '\033[1;33mInstall missing package(s) via sudo dnf? [y/N]: \033[0m'
            read -r confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                echo -e "\033[1;36mExecuting: sudo dnf install -y ${pkgs_to_install[*]}\033[0m"
                sudo dnf install -y "${pkgs_to_install[@]}"
            else
                echo -e "\033[0;33mSkipped. You can manually install with:\033[0m"
                echo -e "  sudo dnf install -y ${pkgs_to_install[*]}"
            fi
        fi

        if "$need_copr_lazygit"; then
            echo ""
            echo -e "\033[1;33mlazygit is available via Fedora COPR (dejan/lazygit).\033[0m"
            printf '\033[1;33mEnable COPR and install lazygit? [y/N]: \033[0m'
            read -r confirm_copr
            if [[ "$confirm_copr" =~ ^[Yy]$ ]]; then
                sudo dnf copr enable -y dejan/lazygit && sudo dnf install -y lazygit
            fi
        fi

        if "$need_starship_sh"; then
            echo ""
            echo -e "\033[1;33mStarship prompt can be installed via its official installer.\033[0m"
            printf '\033[1;33mInstall Starship now? [y/N]: \033[0m'
            read -r confirm_ss
            if [[ "$confirm_ss" =~ ^[Yy]$ ]]; then
                curl -fsSL https://starship.rs/install.sh | sh
            fi
        fi
    else
        echo -e "\033[1;31mNeither pacman nor dnf was detected on this system.\033[0m"
        echo -e "Missing tools: ${missing[*]}"
    fi
}
alias check-tools='install-tools'

# ── Smart Auto-run Fastfetch on Shell Launch ──
if [[ -o interactive ]] && [[ -t 1 ]] && [[ "$TERM" != "dumb" ]] && command -v fastfetch >/dev/null 2>&1; then
    # Skip running inside tmux sessions to avoid cluttering split panes
    if [[ -z "$TMUX" ]]; then
        _ff_smart
    fi
fi
# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
