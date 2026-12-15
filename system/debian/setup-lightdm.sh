#!/bin/sh
set -eu
cd "$(dirname "$0")/lightdm"
sudo apt-get install -y lightdm slick-greeter
sudo install -Dm644 lightdm.conf /etc/lightdm/lightdm.conf
sudo install -Dm644 slick-greeter.conf /etc/lightdm/slick-greeter.conf
sudo install -Dm644 backgrounds/graphite-login.png /usr/local/share/backgrounds/graphite-login.png
sudo systemctl enable lightdm
