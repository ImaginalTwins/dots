
#!/bin/bash

set -e

BUILD="$HOME/.cache/paru-build"

if ! command -v pacman >/dev/null 2>&1; then
    echo "Este script requiere Arch Linux."
    exit 1
fi

if command -v paru >/dev/null 2>&1; then
    echo "Paru ya está instalado."
    exit 0
fi

sudo pacman -S --needed --noconfirm base-devel git

mkdir -p "$(dirname "$BUILD")"

git clone https://aur.archlinux.org/paru.git "$BUILD"

cd "$BUILD"

makepkg -si --noconfirm

echo "Paru instalado correctamente."
