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
bindkey -e
autoload -Uz compinit
compinit -i -d "$ZSH_COMPDUMP"

# Load plugins independently, even if a previous installation was interrupted.
ZSH_PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"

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

# Wrap fzf's Tab binding after compinit, before other plugins wrap ZLE widgets.
if [[ ${ZSH_DISABLE_FZF_TAB:-0} != 1 && -r "$ZSH_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh" ]] && (( $+commands[fzf] )); then
    source "$ZSH_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh"
fi
if [[ ${ZSH_DISABLE_AUTOSUGGESTIONS:-0} != 1 && -r "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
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
fi
unset ATUIN_LOADED atuin_init

# Native ZLE editing: Ctrl-X Ctrl-E opens the current buffer in $VISUAL.
bindkey '^U' backward-kill-line
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M emacs '^X^E' edit-command-line

# Check the running shell, not just the presence of files in the source repository.
dotfiles-check() {
    local failed=0 name flag
    for name flag in _zsh_autosuggest_start ZSH_DISABLE_AUTOSUGGESTIONS _zsh_highlight ZSH_DISABLE_HIGHLIGHTING; do
        if [[ ${(P)flag} == 1 ]]; then
            print -r -- "[OFF] $name"
        elif (( $+functions[$name] )); then
            print -r -- "[OK] $name"
        else
            print -r -- "[FAIL] $name 未加载；运行 ~/.config/zsh/bootstrap-zsh.sh 后重开终端"
            failed=1
        fi
    done
    if [[ ${ZSH_DISABLE_FZF_TAB:-0} == 1 ]]; then
        print -r -- '[OFF] fzf-tab'
    elif (( ! $+commands[fzf] )); then
        print -r -- '[SKIP] fzf-tab：需安装 fzf 才能启用'
    elif [[ $(bindkey '^I') == *fzf-tab-complete ]]; then
        print -r -- '[OK] fzf-tab'
    elif (( $+functions[enable-fzf-tab] )); then
        print -r -- '[OFF] fzf-tab：运行 enable-fzf-tab 可恢复 Tab 绑定'
    else
        print -r -- '[FAIL] fzf-tab 未加载；运行 ~/.config/zsh/bootstrap-zsh.sh 后重开终端'
        failed=1
    fi
    if [[ $(bindkey '^X^E') == *edit-command-line ]] && command -v "${VISUAL:-${EDITOR:-vi}}" >/dev/null; then
        print -r -- "[OK] Ctrl+X Ctrl+E → ${VISUAL:-${EDITOR:-vi}}"
    else
        print -r -- '[FAIL] 检查 Vim 是否安装、VISUAL/EDITOR 和 Ctrl+X Ctrl+E 绑定'
        failed=1
    fi
    if (( $+commands[starship] )) && [[ $PROMPT == *starship* && -r $STARSHIP_CONFIG ]] && starship --version >/dev/null; then
        print -r -- "[OK] Starship: $STARSHIP_CONFIG"
    else
        print -r -- '[FAIL] 检查 starship --version、STARSHIP_CONFIG 和提示符初始化'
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
if [[ ${ZSH_DISABLE_HIGHLIGHTING:-0} != 1 && -r "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
