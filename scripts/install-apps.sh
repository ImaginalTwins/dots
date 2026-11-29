
#!/bin/bash

set -euo pipefail

BUILD="$HOME/.cache/dwl-apps"
PREFIX="/usr/local"

if ! command -v pacman >/dev/null 2>&1; then
    echo "Este instalador requiere Arch Linux."
    exit 1
fi

install_paru() {
    if command -v paru >/dev/null 2>&1; then
        echo "Paru ya está instalado."
        return
    fi

    echo "Instalando dependencias de Paru..."

    sudo pacman -S --needed --noconfirm base-devel git

    local paru_build="$HOME/.cache/paru-build"

    mkdir -p "$(dirname "$paru_build")"

    if [ -d "$paru_build/.git" ]; then
        git -C "$paru_build" pull --ff-only
    else
        git clone https://aur.archlinux.org/paru.git "$paru_build"
    fi

    cd "$paru_build"
    makepkg -si --noconfirm
}

install_paru

echo "Instalando dependencias..."

sudo pacman -S --needed --noconfirm \
    base-devel \
    git \
    meson \
    ninja \
    pkgconf \
    wayland \
    wayland-protocols \
    wlroots \
    libinput \
    libxkbcommon \
    pixman \
    gtk3 \
    gtk4 \
    glib2 \
    pango \
    cairo \
    gdk-pixbuf2 \
    systemd-libs \
    scdoc \
    rust \
    cmake \
    freetype2 \
    fontconfig \
    libxcb \
    python \
    thunar \
    waybar \
    file-roller \
    polkit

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

echo "Compilando aplicaciones..."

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

echo "Instalando Soteria..."

paru -S --needed --noconfirm soteria-git

echo "Verificando instalaciones..."

for app in wofi swaybg slurp mako makoctl alacritty thunar waybar file-roller soteria; do
    if command -v "$app" >/dev/null 2>&1; then
        printf '%s: instalado\n' "$app"
    else
        printf '%s: no encontrado\n' "$app"
    fi
done

echo "Entorno dwl preparado correctamente."
