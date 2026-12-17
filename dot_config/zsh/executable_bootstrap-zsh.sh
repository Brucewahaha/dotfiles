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

data="${XDG_DATA_HOME:-$HOME/.local/share}"
plugins="$data/zsh/plugins"
mkdir -p "$plugins"

retry() {
    attempt=1
    until "$@"; do
        if [ "$attempt" -ge 3 ]; then return 1; fi
        attempt=$((attempt + 1))
        echo "[Zsh] 下载失败，重试 $attempt/3 ..." >&2
        sleep 2
    done
}

install_plugin() {
    name=$1
    dest="$plugins/$name"
    url="https://github.com/zsh-users/$name.git"
    entry="$name.zsh"
    if [ "$name" = fzf-tab ]; then
        url=https://github.com/Aloxaf/fzf-tab.git
        entry=fzf-tab.plugin.zsh
    fi
    old="$data/zim/modules/$name"
    if [ ! -e "$dest" ]; then
        # Reuse complete Git checkouts from earlier deployments, not Zim's init.zsh.
        if [ -d "$old/.git" ] && [ -s "$old/$entry" ] && [ "$(git -C "$old" remote get-url origin)" = "$url" ]; then
            echo "[Zsh] 从旧安装复用 $name"
            git clone --no-hardlinks "$old" "$dest" || return 1
            git -C "$dest" remote set-url origin "$url" || return 1
        else
            echo "[Zsh] 下载 $name"
            retry git clone --depth 1 "$url" "$dest" || return 1
        fi
    fi
    if [ "$action" = update ]; then
        [ -d "$dest/.git" ] || return 1
        retry git -C "$dest" pull --ff-only || return 1
    fi
    [ -s "$dest/$entry" ] || return 1
    echo "[OK] $name"
}

failed=0
for plugin in zsh-autosuggestions zsh-syntax-highlighting fzf-tab; do
    if ! install_plugin "$plugin"; then
        echo "[FAIL] $plugin：检查网络和 $plugins/$plugin，修复后重新运行本脚本。" >&2
        failed=1
    fi
done
if ! command -v fzf >/dev/null; then
    echo '[fzf-tab] 未找到 fzf，安装 fzf 并重开终端后即可启用。'
fi
echo '[Zsh] 运行 exec zsh -l，然后用 dotfiles-check 验证。'
exit "$failed"
