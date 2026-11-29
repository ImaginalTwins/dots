
#!/bin/bash

set -euo pipefail

BUILD="$HOME/.cache/dwl-apps"
PREFIX="/usr/local"

if ! command -v pacman >/dev/null 2>&1; then
    echo "Este instalador requiere Arch Linux."
    exit 1
fi

echo "Instalando dependencias..."

sudo pacman -S --needed --noconfirm \
    base-devel \
    git \
    meson \
    ninja \
    pkgconf \
    wayland \
    wayland-protocols \
    gtk3 \
    glib2 \
    pango \
    cairo \
    gdk-pixbuf2 \
    libxkbcommon \
    systemd-libs \
    scdoc \
    rust \
    cmake \
    freetype2 \
    fontconfig \
    libxcb \
    waybar \
    python

mkdir -p "$BUILD"

clone_or_update() {
    local name="$1"
    local repo="$2"
    local dir="$BUILD/$name"

    if [ -d "$dir/.git" ]; then
        git -C "$dir" pull --ff-only
    else
        git clone --depth 1 "$repo" "$dir"
    fi
}

build_meson() {
    local name="$1"
    local repo="$2"
    local dir="$BUILD/$name"

    echo "Compilando $name..."

    clone_or_update "$name" "$repo"

    rm -rf "$dir/build"

    meson setup "$dir/build" "$dir" \
        --prefix="$PREFIX" \
        --buildtype=release

    ninja -C "$dir/build"

    sudo ninja -C "$dir/build" install
}

build_meson \
    "wofi" \
    "https://github.com/SimplyCEO/wofi.git"

build_meson \
    "swaybg" \
    "https://github.com/swaywm/swaybg.git"

build_meson \
    "slurp" \
    "https://github.com/emersion/slurp.git"

build_meson \
    "mako" \
    "https://github.com/emersion/mako.git"

echo "Compilando Alacritty..."

clone_or_update \
    "alacritty" \
    "https://github.com/alacritty/alacritty.git"

cd "$BUILD/alacritty"

cargo build --release --no-default-features --features=wayland

sudo install -Dm755 target/release/alacritty \
    "$PREFIX/bin/alacritty"

if command -v tic >/dev/null 2>&1; then
    sudo tic -xe alacritty,alacritty-direct extra/alacritty.info
fi

echo "Instalación completada."

for app in wofi swaybg slurp mako makoctl alacritty; do
    if command -v "$app" >/dev/null 2>&1; then
        printf '%s: instalado\n' "$app"
    else
        printf '%s: no encontrado\n' "$app"
    fi
done
