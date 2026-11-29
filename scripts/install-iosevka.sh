
#!/bin/bash

set -e

FONT="Iosevka"
VERSION="v3.5.1"
URL="https://github.com/ryanoasis/nerd-fonts/releases/download/$VERSION/$FONT.tar.xz"
BUILD="$HOME/.cache/iosevka-nerd"
DEST="$HOME/.local/share/fonts/Iosevka"

install_package() {
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm "$@"
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y "$@"
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y "$@"
    elif command -v xbps-install >/dev/null 2>&1; then
        sudo xbps-install -y "$@"
    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper install -y "$@"
    else
        echo "No se pudo detectar el gestor de paquetes."
        exit 1
    fi
}

MISSING=()

command -v curl >/dev/null 2>&1 || MISSING+=(curl)
command -v tar >/dev/null 2>&1 || MISSING+=(tar)

if [ "${#MISSING[@]}" -gt 0 ]; then
    echo "Instalando dependencias..."
    install_package "${MISSING[@]}"
fi

mkdir -p "$BUILD" "$DEST"

echo "Descargando Iosevka Nerd Font..."

curl -fL "$URL" -o "$BUILD/iosevka.tar.xz"

echo "Instalando fuentes..."

tar -xf "$BUILD/iosevka.tar.xz" -C "$DEST"

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$DEST"
else
    echo "Instalando fontconfig..."
    install_package fontconfig
    fc-cache -f "$DEST"
fi

rm -rf "$BUILD"

echo "Iosevka Nerd Font instalada correctamente."
