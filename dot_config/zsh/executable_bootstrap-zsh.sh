#!/bin/sh
set -eu

case "${1:-}" in
    ''|core) action=install ;;
    --update) action=update ;;
    *) echo 'Usage: bootstrap-zsh.sh [--update]' >&2; exit 2 ;;
esac
for tool in git zsh; do
    command -v "$tool" >/dev/null || { echo "Install $tool first." >&2; exit 1; }
done

export ZIM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zim"
export ZIM_CONFIG_FILE="$HOME/.config/zsh/.zimrc"
repo="$ZIM_HOME/zimfw"
if [ ! -d "$repo/.git" ]; then
    git clone --depth 1 https://github.com/zimfw/zimfw.git "$repo"
elif [ "$action" = update ]; then
    git -C "$repo" pull --ff-only
fi
zsh -f -c 'source "$ZIM_HOME/zimfw/zimfw.zsh" "$1"' bootstrap "$action"
if ! command -v starship >/dev/null; then
    echo 'Install Starship for the prompt: https://starship.rs/guide/#installation' >&2
fi
