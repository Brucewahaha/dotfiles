# Distinguish vi command mode (steady block) from insert mode (blinking block).
VI_MODE_SET_CURSOR=true
VI_MODE_CURSOR_NORMAL=2
VI_MODE_CURSOR_INSERT=1

# Make user-installed commands available before detecting shell integrations.
[ -r "$HOME/.local/bin/env" ] && source "$HOME/.local/bin/env"
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" $path)
[ -r "$HOME/.config/zsh/env.local.zsh" ] && source "$HOME/.config/zsh/env.local.zsh"

# Initialize Homebrew before loading tools installed through it.
for brew_bin in \
    "$HOME/.linuxbrew/bin/brew" \
    "/home/linuxbrew/.linuxbrew/bin/brew" \
    "/opt/homebrew/bin/brew"; do
    if [[ -x "$brew_bin" ]]; then
        eval "$("$brew_bin" shellenv)"
        break
    fi
done

# Prefer Vim for command-line editing, with the system vi as a fallback.
if (( $+commands[vim] )); then
    export EDITOR=vim
    export VISUAL=vim
elif (( $+commands[vi] )); then
    export EDITOR=vi
    export VISUAL=vi
fi

# Keep history and completion caches outside the configuration directory.
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
ZSH_COMPDUMP="$ZSH_CACHE_DIR/.zcompdump-$HOST-$ZSH_VERSION"
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d $ZSH_CACHE_DIR ]] || mkdir -p -m 700 "$ZSH_CACHE_DIR"
[[ -d ${HISTFILE:h} ]] || mkdir -p -m 700 "${HISTFILE:h}"
# Keep using an existing history until it is explicitly migrated.
if [[ ! -e $HISTFILE ]]; then
    if [[ -f $HOME/.zsh_history ]]; then
        HISTFILE="$HOME/.zsh_history"
    elif [[ -f $HOME/.config/zsh/.zsh_history ]]; then
        HISTFILE="$HOME/.config/zsh/.zsh_history"
    fi
fi
HISTSIZE=50000
SAVEHIST=50000

setopt extended_history share_history hist_ignore_space hist_ignore_dups hist_expire_dups_first
setopt auto_cd interactive_comments
bindkey -v
autoload -Uz compinit
compinit -i -d "$ZSH_COMPDUMP"

# Zimfw generates init.zsh during bootstrap. Shell startup stays offline.
ZIM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zim"
ZIM_CONFIG_FILE="$HOME/.config/zsh/.zimrc"
zstyle ':omz:alpha:lib:git' async-prompt no
if [[ -r "$ZIM_HOME/init.zsh" ]]; then
    source "$ZIM_HOME/init.zsh"
fi

# 加载个人别名
if [ -f "$HOME/.config/zsh/aliases.zsh" ]; then
    source "$HOME/.config/zsh/aliases.zsh"
fi

# 初始化 zoxide
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# 初始化 direnv
if (( $+commands[direnv] )); then
    eval "$(direnv hook zsh)"
fi

# 初始化 fzf
if (( $+commands[fzf] )); then
    fzf_prefix="${HOMEBREW_PREFIX:-/usr/local}/opt/fzf"

    for fzf_script in \
        "$fzf_prefix/shell/key-bindings.zsh" \
        "/usr/share/fzf/key-bindings.zsh" \
        "/usr/share/doc/fzf/examples/key-bindings.zsh" \
        "$HOME/.fzf/shell/key-bindings.zsh"; do
        if [[ -r "$fzf_script" ]]; then
            source "$fzf_script"
            break
        fi
    done

    for fzf_script in \
        "$fzf_prefix/shell/completion.zsh" \
        "/usr/share/fzf/completion.zsh" \
        "/usr/share/doc/fzf/examples/completion.zsh" \
        "$HOME/.fzf/shell/completion.zsh"; do
        if [[ -r "$fzf_script" ]]; then
            source "$fzf_script"
            break
        fi
    done
fi

# Initialize Atuin after fzf so Ctrl-R opens Atuin history search.
ATUIN_LOADED=0
if (( $+commands[atuin] )); then
    if atuin_init="$(atuin init zsh --disable-up-arrow)" && eval "$atuin_init"; then
        ATUIN_LOADED=1
    else
        print -u2 'warning: Atuin initialization failed; using native history search'
    fi
fi

if (( ! ATUIN_LOADED )); then
    bindkey -M emacs '^R' history-incremental-search-backward
    bindkey -M viins '^R' history-incremental-search-backward
fi
unset ATUIN_LOADED atuin_init

# Keep familiar Emacs editing keys in vi insert mode.
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^B' backward-char
bindkey -M viins '^F' forward-char
bindkey -M viins '^P' up-history
bindkey -M viins '^N' down-history
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^U' backward-kill-line
bindkey -M viins '^K' kill-line
bindkey -M viins '^D' delete-char-or-list
bindkey -M viins '^Y' yank
bindkey -M viins '^_' undo
bindkey -M viins '^[b' backward-word
bindkey -M viins '^[f' forward-word

# Edit long command lines in Vim with Ctrl-X Ctrl-E from either vi mode.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M emacs '^X^E' edit-command-line
bindkey -M viins '^X^E' edit-command-line
bindkey -M vicmd '^X^E' edit-command-line

# Check the running shell, not just the presence of files in the source repository.
dotfiles-check() {
    local failed=0 name
    for name in zimfw _zsh_autosuggest_start _zsh_highlight git_current_branch extract web_search; do
        if (( $+functions[$name] )); then
            print -r -- "[OK] $name"
        else
            print -r -- "[FAIL] $name not loaded"
            failed=1
        fi
    done
    if (( $+commands[starship] )) && [[ $PROMPT == *starship* && -r $STARSHIP_CONFIG ]] && starship --version >/dev/null; then
        print -r -- "[OK] Starship: $STARSHIP_CONFIG"
    else
        print -r -- '[FAIL] Check Starship, STARSHIP_CONFIG and the active prompt'
        failed=1
    fi
    return $failed
}

# Keep host-specific aliases and environment variables out of chezmoi-managed files.
[ -r "$HOME/.config/zsh/local.zsh" ] && source "$HOME/.config/zsh/local.zsh"

if (( $+commands[starship] )); then
    export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$HOME/.config/starship.toml}"
    eval "$(starship init zsh)"
fi

# Syntax highlighting must be loaded after all other ZLE widgets and hooks.
if [[ -r ${ZSH_HIGHLIGHT_FILE:-} ]]; then
    source "$ZSH_HIGHLIGHT_FILE"
fi
