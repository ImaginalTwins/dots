#!/bin/sh
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
SRC="$HOME/.local/src"
NERD=3.5.1
FONT=GoogleSansCode

die() { echo "$*" >&2; exit 1; }

command -v pacman >/dev/null 2>&1 || die "Este script es solo para Arch Linux"
[ "$(id -u)" -ne 0 ] || die "No ejecutar como root"

case $(uname -m) in
    x86_64) NVIM_ARCH=x86_64 FETCH_ARCH=amd64 TS_ARCH=x64 ;;
    aarch64) NVIM_ARCH=arm64 FETCH_ARCH=aarch64 TS_ARCH=arm64 ;;
    *) die "Arquitectura no soportada: $(uname -m)" ;;
esac

sudo pacman -Syu --needed \
    base-devel git curl xz ncurses libx11 libxft libxinerama freetype2 fontconfig \
    xorg-server xorg-xinit xorg-xauth xorg-xsetroot xorg-setxkbmap xf86-input-libinput \
    dunst xwallpaper scrot xclip pcmanfm gvfs mesa dbus pulseaudio libpulse ripgrep zsh starship

FONTS="$HOME/.local/share/fonts/${FONT}Nerd"
mkdir -p "$FONTS" "$SRC" "$HOME/Images" "$HOME/.config/dunst"
curl -fL -o "$SRC/$FONT.tar.xz" \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/v$NERD/$FONT.tar.xz"
tar -xf "$SRC/$FONT.tar.xz" -C "$FONTS"
fc-cache -f

build() {
    [ -d "$SRC/$1" ] || git clone "https://git.suckless.org/$1" "$SRC/$1"
    git -C "$SRC/$1" checkout -q "$2"
    for d in "$DIR/$1"/*.diff; do
        [ -f "$d" ] || continue
        git -C "$SRC/$1" apply --reverse --check "$d" 2>/dev/null || git -C "$SRC/$1" apply "$d"
    done
    cp -p "$DIR/$1/config.h" "$SRC/$1/config.h"
    make -C "$SRC/$1" clean all
    sudo make -C "$SRC/$1" install
    cp -p "$DIR/$1/config.h" "$SRC/$1/.config.instalado"
}
build dwm 6.8
build dmenu 5.4
build st 0.9.3

for f in "$DIR"/bin/*; do
    sudo install -m755 "$f" "/usr/local/bin/${f##*/}"
done

put() {
    [ ! -e "$2" ] || cp "$2" "$2.bak"
    cp "$1" "$2"
}
put "$DIR/home/xinitrc" "$HOME/.xinitrc"
put "$DIR/home/xserverrc" "$HOME/.xserverrc"
put "$DIR/home/dunstrc" "$HOME/.config/dunst/dunstrc"
put "$DIR/home/zshrc" "$HOME/.zshrc"
put "$DIR/home/starship.toml" "$HOME/.config/starship.toml"
chmod +x "$HOME/.xserverrc"

ZSH=$(command -v zsh)
[ "$SHELL" = "$ZSH" ] || chsh -s "$ZSH"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fetch() {
    curl -fL -o "$TMP/$2" "https://github.com/$1/releases/latest/download/$2"
}
unpack() {
    sudo rm -rf "$2"
    sudo mkdir -p "$2"
    sudo tar -xzf "$TMP/$1" -C "$2" --no-same-owner --strip-components="$3"
}

fetch neovim/neovim "nvim-linux-$NVIM_ARCH.tar.gz"
unpack "nvim-linux-$NVIM_ARCH.tar.gz" /opt/nvim 1
sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim

fetch fastfetch-cli/fastfetch "fastfetch-linux-$FETCH_ARCH.tar.gz"
unpack "fastfetch-linux-$FETCH_ARCH.tar.gz" /opt/fastfetch 2
sudo ln -sf /opt/fastfetch/bin/fastfetch /usr/local/bin/fastfetch

fetch tree-sitter/tree-sitter "tree-sitter-linux-$TS_ARCH.gz"
gunzip "$TMP/tree-sitter-linux-$TS_ARCH.gz"
sudo install -m755 "$TMP/tree-sitter-linux-$TS_ARCH" /usr/local/bin/tree-sitter

NVCONF="$HOME/.config/nvim"
if ! grep -q "NvChad/NvChad" "$NVCONF/init.lua" 2>/dev/null; then
    STAMP=$(date +%Y%m%d-%H%M%S)
    for d in "$NVCONF" "$HOME/.local/share/nvim" "$HOME/.local/state/nvim" "$HOME/.cache/nvim"; do
        [ ! -e "$d" ] || mv "$d" "$d.bak-$STAMP"
    done
    git clone --depth 1 https://github.com/NvChad/starter "$NVCONF"
    rm -rf "$NVCONF/.git"
    sed -i 's/theme = "onedark"/theme = "gruvbox"/' "$NVCONF/lua/chadrc.lua"
    /usr/local/bin/nvim --headless "+Lazy! sync" +qa ||
        echo "Aviso: abre nvim para terminar de instalar los plugins"
fi

echo "Listo. Copia Image6.jpg a ~/Images/ y ejecuta: startx"
