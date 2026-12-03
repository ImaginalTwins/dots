#!/bin/sh
# Instalacion para Arch, Debian/Ubuntu, Void y Fedora (y derivadas).
# En otras distros: instala las dependencias a mano y usa SKIP_DEPS=1 ./install.sh
# Ejecutar como tu usuario (usa sudo cuando hace falta).
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
SRC="$HOME/.local/src"
NERD=3.5.1
FONT=GoogleSansCode

die() { echo "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }

[ "$(id -u)" -ne 0 ] || die "No ejecutar como root"
has sudo || die "Falta sudo: instalalo y agrega tu usuario antes de continuar"

install_deps() {
    if has pacman; then
        set -- base-devel git curl xz libx11 libxft libxinerama freetype2 fontconfig \
            xorg-server xorg-xinit xorg-xauth xorg-xsetroot xorg-setxkbmap \
            xf86-input-libinput alacritty dunst xwallpaper scrot xclip thunar \
            mesa dbus pulseaudio libpulse
        sudo pacman -Syu --needed "$@"
    elif has apt-get; then
        set -- build-essential pkg-config git curl ca-certificates xz-utils \
            libx11-dev libxft-dev libxinerama-dev libfreetype-dev libfontconfig-dev \
            xserver-xorg xinit xauth x11-xserver-utils x11-xkb-utils \
            alacritty dunst xwallpaper scrot xclip thunar \
            libgl1-mesa-dri dbus dbus-user-session pulseaudio pulseaudio-utils
        sudo apt-get update
        sudo apt-get install "$@"
    elif has xbps-install; then
        set -- base-devel git curl xz libX11-devel libXft-devel libXinerama-devel \
            freetype-devel fontconfig-devel xorg-minimal xinit xsetroot setxkbmap \
            alacritty dunst xwallpaper scrot xclip Thunar \
            mesa-dri dbus pulseaudio pulseaudio-utils
        sudo xbps-install -Su "$@"
    elif has dnf; then
        # --allowerasing: permite reemplazar el servidor de audio que trae Fedora
        sudo dnf install --allowerasing gcc make pkgconf-pkg-config git curl xz \
            libX11-devel libXft-devel libXinerama-devel freetype-devel fontconfig-devel \
            xorg-x11-server-Xorg xorg-x11-xinit xorg-x11-drv-libinput xorg-x11-xauth \
            xsetroot setxkbmap alacritty dunst xwallpaper scrot xclip Thunar \
            mesa-dri-drivers dbus-daemon pulseaudio pulseaudio-utils
    else
        die "Distro no reconocida. Instala: compilador, make, git, curl, xz, headers de
X11/Xft/Xinerama/freetype/fontconfig, Xorg, xinit, xsetroot, setxkbmap, alacritty,
dunst, xwallpaper, scrot, xclip, thunar, dbus, pactl. Luego: SKIP_DEPS=1 ./install.sh"
    fi
}

[ "${SKIP_DEPS:-0}" = 1 ] || install_deps

# fuente
FONTS="$HOME/.local/share/fonts/${FONT}Nerd"
mkdir -p "$FONTS" "$SRC" "$HOME/Images" "$HOME/.config/dunst"
curl -fL -o "$SRC/$FONT.tar.xz" \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/v$NERD/$FONT.tar.xz"
tar -xf "$SRC/$FONT.tar.xz" -C "$FONTS"
fc-cache -f

build() { # nombre version
    [ -d "$SRC/$1" ] || git clone "https://git.suckless.org/$1" "$SRC/$1"
    git -C "$SRC/$1" checkout -q "$2"
    for d in "$DIR/$1"/*.diff; do   # parches, si hay (no se aplican dos veces)
        [ -f "$d" ] || continue
        git -C "$SRC/$1" apply --reverse --check "$d" 2>/dev/null || git -C "$SRC/$1" apply "$d"
    done
    cp -p "$DIR/$1/config.h" "$SRC/$1/config.h"
    make -C "$SRC/$1" clean all
    sudo make -C "$SRC/$1" install
    cp -p "$DIR/$1/config.h" "$SRC/$1/.config.instalado"   # lo usa actualizar.sh
}
build dwm 6.8
build dmenu 5.4

for f in "$DIR"/bin/*; do
    sudo install -m755 "$f" "/usr/local/bin/${f##*/}"
done

put() { # origen destino  (guarda copia si ya existia)
    [ ! -e "$2" ] || cp "$2" "$2.bak"
    cp "$1" "$2"
}
put "$DIR/home/xinitrc"   "$HOME/.xinitrc"
put "$DIR/home/xserverrc" "$HOME/.xserverrc"
put "$DIR/home/dunstrc"   "$HOME/.config/dunst/dunstrc"
chmod +x "$HOME/.xserverrc"

echo "Listo. Copia Image6.jpg a ~/Images/ y ejecuta: startx"
