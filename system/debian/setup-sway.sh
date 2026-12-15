#!/bin/sh

set -eu

if [ ! -r /etc/os-release ]; then
    printf '%s\n' 'Cannot determine the operating system.' >&2
    exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release

if [ "${ID:-}" != debian ] || [ "${VERSION_ID:-}" != 13 ]; then
    printf '%s\n' 'This bootstrap supports Debian 13 only.' >&2
    exit 1
fi

backports="${VERSION_CODENAME:-trixie}-backports"
packages='sway waybar mako-notifier wofi swaylock swayidle swaybg wl-clipboard cliphist wtype grim slurp jq network-manager-gnome blueman upower pipewire pipewire-pulse wireplumber fcitx5 fcitx5-chinese-addons fcitx5-frontend-gtk3 fcitx5-frontend-gtk4 fcitx5-frontend-qt5 fcitx5-frontend-qt6 fcitx5-config-qt im-config brightnessctl playerctl pavucontrol kitty dolphin kio-extras ffmpegthumbs xarchiver 7zip gnome-keyring libnotify-bin lxpolkit nwg-bar nwg-displays azote nwg-look wlogout qt5ct qt6ct xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk fonts-noto-core fonts-noto-cjk fonts-font-awesome'

sudo apt-get update

# Keep xkbcommon libraries on one version when another desktop pulled backports.
case $(dpkg-query -W -f='${Version}' libxkbcommon0 2>/dev/null || true) in
    *~bpo*) sudo apt-get install -y -t "$backports" libxkbregistry0 ;;
esac

# shellcheck disable=SC2086
sudo apt-get install -y $packages
im-config -n fcitx5
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service
mkdir -p "$HOME/.config/sway"
[ -e "$HOME/.config/sway/local" ] || : > "$HOME/.config/sway/local"
[ -e "$HOME/.config/sway/outputs" ] || : > "$HOME/.config/sway/outputs"

printf '%s\n' 'Sway packages are ready. Select the sway profile in chezmoi.'
