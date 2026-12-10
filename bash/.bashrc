# Bash — Arch Linux

# Environment
export EDITOR="nvim"
export VISUAL="$EDITOR"
export NVM_DIR="$HOME/.nvm"
export BUN_INSTALL="$HOME/.bun"

# Prepend paths without creating duplicate entries.
path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1:$PATH" ;;
    esac
}

path_prepend "$BUN_INSTALL/bin"
path_prepend "$HOME/.local/bin"

# Remove inherited duplicate PATH entries.
path_deduplicate() {
    local entry
    local -a entries unique
    local -A seen=()

    IFS=: read -ra entries <<< "$PATH"

    for entry in "${entries[@]}"; do
        [[ -n "$entry" ]] || continue
        [[ -z "${seen[$entry]+x}" ]] || continue

        seen["$entry"]=1
        unique+=("$entry")
    done

    local IFS=:
    PATH="${unique[*]}"
}

path_deduplicate

export PATH
unset -f path_prepend path_deduplicate

# Interactive shells only.
[[ $- == *i* ]] || return

# Disable terminal software flow control for Tmux's Ctrl+S prefix.
[[ -t 0 ]] && stty -ixon

# Node Version Manager
[[ -s "$NVM_DIR/nvm.sh" ]] &&
    source "$NVM_DIR/nvm.sh"

[[ -s "$NVM_DIR/bash_completion" ]] &&
    source "$NVM_DIR/bash_completion"

# Shell integrations
if command -v fzf &>/dev/null; then
    eval "$(fzf --bash)"
fi

if command -v zoxide &>/dev/null; then
    eval "$(zoxide init --cmd cd bash)"
fi

# General aliases
alias grep='grep --color=auto'

# Directory navigation and listing
if command -v eza &>/dev/null; then
    alias ls='eza --icons=auto --group-directories-first'

    alias lg='ls -lah --git'
    alias ld='eza -D --icons=auto'
    alias lf='eza -f --icons=auto'

    # Sorting
    alias lt='eza -lh --icons=auto --sort=modified --reverse'
    alias lsize='eza -lh --icons=auto --sort=size --reverse'
    alias lext='eza -lh --icons=auto --sort=extension'

    # Tree views
    alias tree='eza -T --icons=auto --level=3 --group-directories-first'
    alias treea='tree -a'
    alias treed='tree -D'
    alias treep='tree --ignore-glob="node_modules|.git|dist|build|.next|coverage|.cache|.turbo"'
else
    alias ls='ls --color=auto'
fi

alias l='ls'
alias ll='ls -lh'
alias la='ls -a'
alias lla='ls -lah'

# Prompt
if command -v starship &>/dev/null; then
    eval "$(starship init bash)"
else
    PS1='[\u@\h \W]\$ '
fi

# Shared shell history
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoredups:ignorespace

shopt -s histappend

__bash_history_sync() {
    [[ -n "${HISTFILE:-}" ]] || return 0

    builtin history -a || return
    [[ -r "$HISTFILE" ]] || return 0

    builtin history -c
    builtin history -r
}

if [[ " ${PROMPT_COMMAND[*]} " != *" __bash_history_sync "* ]]; then
    PROMPT_COMMAND+=(__bash_history_sync)
fi

# Refresh shared history before FZF search.
if declare -F __fzf_history__ >/dev/null; then
    __fzf_shared_history__() {
        __bash_history_sync
        __fzf_history__
    }

    bind -x '"\C-r": __fzf_shared_history__'
fi

# Fastfetch — Tmux-aware rendering
if command -v fastfetch &>/dev/null; then
    fastfetch() {
        if [[ -n "${TMUX:-}" ]]; then
            command fastfetch --logo-type builtin --logo arch "$@"
        else
            command fastfetch "$@"
        fi
    }

    # Display system information only in regular terminals.
    if [[ -t 1 && -z "${TMUX:-}" &&
          -z "${GHOSTTY_QUICK_TERMINAL:-}" ]]; then
        fastfetch
    fi
fi
