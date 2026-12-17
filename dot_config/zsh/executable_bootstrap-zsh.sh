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

export PATH="$HOME/.local/bin:$PATH"
if command -v starship >/dev/null; then
    echo "[Starship] Already installed: $(command -v starship)"
else
    for tool in curl tar; do
        command -v "$tool" >/dev/null || { echo "Install $tool or install Starship manually first." >&2; exit 1; }
    done
    echo '[Starship] Downloading the official installer and installing to ~/.local/bin ...'
    mkdir -p "$HOME/.local/bin"
    installer=$(mktemp "${TMPDIR:-/tmp}/starship-install.XXXXXXXX")
    trap 'rm -f "$installer"' EXIT
    curl -fsSL --retry 2 https://starship.rs/install.sh -o "$installer"
    sh "$installer" --yes --bin-dir "$HOME/.local/bin"
fi
version=$(starship --version)
printf '%s\n' "$version" | head -n 1

echo '[Zimfw] Preparing framework and modules ...'
export ZIM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zim"
export ZIM_CONFIG_FILE="$HOME/.config/zsh/.zimrc"
repo="$ZIM_HOME/zimfw"
if [ ! -d "$repo/.git" ]; then
    git clone --depth 1 https://github.com/zimfw/zimfw.git "$repo"
elif [ "$action" = update ]; then
    git -C "$repo" pull --ff-only
fi
zsh -f -c 'source "$ZIM_HOME/zimfw/zimfw.zsh" "$1"' bootstrap "$action"
test -s "$ZIM_HOME/init.zsh" || { echo 'Missing Zimfw init.zsh' >&2; exit 1; }
echo '[Zsh] Ready. Run exec zsh -l, then dotfiles-check.'
