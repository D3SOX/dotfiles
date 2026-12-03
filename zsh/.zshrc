# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Enable colors and change prompt:
autoload -U colors && colors

# History in cache directory:
HISTSIZE=1000
SAVEHIST=$HISTSIZE
[[ -d ~/.cache/zsh ]] || mkdir -p -- ~/.cache/zsh
HISTFILE=~/.cache/zsh/history

# Basic auto/tab complete:
autoload -U compinit && compinit

zstyle ':completion:*' menu no
# Auto complete with case insenstivity
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
# Auto complete color
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
# Add directory preview for cd
zstyle ':fzf-tab:*' fzf-min-height 12
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 -hg --color=always --group-directories-first --icons=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 -hg --color=always --group-directories-first --icons=always $realpath'

zmodload zsh/complist

# Options

# ignore duplicates in history
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups
# don't save invalid commands to history
autoload -Uz add-zsh-hook

dont_save_invalid_commands() {
    local -a words
    words=(${(z)1})

    (( ${#words} )) || return 1

    local cmd=$words[1]

    # Save it only if Zsh recognizes the command
    whence "$cmd" >/dev/null 2>&1 || return 1

    return 0
}

add-zsh-hook zshaddhistory dont_save_invalid_commands
# save each command's beginning timestamp and the duration to the history file
setopt extended_history
# remove command lines from the history list when the first character on the
# line is a space
setopt hist_ignore_space
# share history between all sessions
setopt sharehistory
# allow comments in commands pasted into an interactive shell
setopt interactivecomments
# if a command is issued that can't be executed as a normal command, and the
# command is the name of a directory, perform the cd command to that directory.
setopt auto_cd
# display PID when suspending processes as well
setopt longlistjobs
# report the status of backgrounds jobs immediately
setopt notify
# whenever a command completion is attempted, make sure the entire command path
# is hashed first.
setopt hash_list_all
# not just at the end
setopt completeinword
# Don't send SIGHUP to background processes when the shell exits.
setopt nohup
# make cd push the old directory onto the directory stack.
setopt auto_pushd
# avoid "beep"ing
setopt nobeep
# don't push the same dir twice.
setopt pushd_ignore_dups
# * shouldn't match dotfiles. ever.
setopt noglobdots
# use zsh style word splitting
setopt noshwordsplit
# don't error out when unset parameters are used
setopt unset
# enable corrections
setopt CORRECT

# Keybindings
source ~/.bindings.zsh
# Aliases
source ~/.aliases.zsh

# Plugins
# fzf key bindings and completion (Ctrl-T, Ctrl-R, Alt-C, **<Tab>)
source <(fzf --zsh)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
source /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh
source /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh

# Shell integrations

# Zoxide
eval "$(zoxide init zsh)"
# Oh my posh
eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/zen.toml)"

if [ "$TERM_PROGRAM" != "vscode" ]; then
    fastfetch -c pfetch
fi

# rpak completions (also used for flatpak, which is aliased to rpak)
(( $+commands[rpak] )) && source <(rpak completion zsh)

# Let terminal pinentry (used when remote) prompt in this terminal.
export GPG_TTY=$TTY

# Use beam shape cursor on startup.
echo -ne '\e[5 q'

# Refresh Waypipe's connection after reattaching to tmux, then use a beam cursor.
preexec() {
    if [[ -n "$TMUX" ]]; then
        local tmux_wayland_display tmux_session_type

        tmux_wayland_display=$(tmux show-environment WAYLAND_DISPLAY 2>/dev/null)
        if [[ "$tmux_wayland_display" == WAYLAND_DISPLAY=* ]]; then
            export WAYLAND_DISPLAY="${tmux_wayland_display#WAYLAND_DISPLAY=}"
        fi

        tmux_session_type=$(tmux show-environment XDG_SESSION_TYPE 2>/dev/null)
        if [[ "$tmux_session_type" == XDG_SESSION_TYPE=* ]]; then
            export XDG_SESSION_TYPE="${tmux_session_type#XDG_SESSION_TYPE=}"
        fi
    fi

    echo -ne '\e[5 q'
}

___MY_VMOPTIONS_SHELL_FILE="${HOME}/.jetbrains.vmoptions.sh"; if [ -f "${___MY_VMOPTIONS_SHELL_FILE}" ]; then . "${___MY_VMOPTIONS_SHELL_FILE}"; fi
