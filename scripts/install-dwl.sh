
#!/bin/sh

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BUILD_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/dwl-build"
REPO="https://git.suckless.org/dwl"
PATCH="$ROOT/dwl/patches/ipc.patch"

mkdir -p "$BUILD_DIR"

if [ ! -d "$BUILD_DIR/.git" ]; then
    git clone --branch v0.9 --depth 1 "$REPO" "$BUILD_DIR"
fi

cd "$BUILD_DIR"

if git apply --check "$PATCH"; then
    git apply "$PATCH"
elif ! git apply --reverse --check "$PATCH"; then
    printf '%s\n' "No se pudo aplicar ipc.patch"
    exit 1
fi

cp "$ROOT/.config/dwl/config.h" config.h

make clean
make

sudo install -Dm755 dwl /usr/local/bin/dwl

printf '%s\n' "dwl instalado correctamente"
