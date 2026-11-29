
#!/bin/bash

set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD="$HOME/.cache/dwl-build"

if ! command -v pacman >/dev/null 2>&1; then
    echo "Este instalador requiere Arch Linux."
    exit 1
fi

echo "Instalando dependencias de compilacion..."

sudo pacman -S --needed --noconfirm \
    base-devel \
    git \
    wayland \
    wayland-protocols \
    wlroots \
    libinput \
    libxkbcommon \
    pixman \
    pkgconf

mkdir -p "$(dirname "$BUILD")"

if [ ! -d "$BUILD/.git" ]; then
    git clone --branch v0.9 --depth 1 \
        https://git.suckless.org/dwl "$BUILD"
fi

cd "$BUILD"

PATCH="$ROOT/dwl/patches/ipc.patch"

if git apply --check "$PATCH"; then
    git apply "$PATCH"
elif ! git apply --reverse --check "$PATCH"; then
    echo "Error: no se pudo aplicar el parche IPC."
    exit 1
fi

cp "$ROOT/.config/dwl/config.h" config.h

echo "Compilando dwl..."

make clean
make

echo "Instalando dwl..."

sudo install -Dm755 dwl /usr/local/bin/dwl

echo "dwl 0.9 instalado correctamente."

