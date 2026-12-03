#!/bin/sh

set -e
SRC=$(cd "${1:-.}" && pwd)

for d in .config Images; do
    if [ ! -d "$SRC/$d" ]; then
        echo "No existe $SRC/$d, se omite"
        continue
    fi
    if [ "$SRC/$d" -ef "$HOME/$d" ]; then
        echo "$d ya esta en $HOME, se omite"
        continue
    fi
    mkdir -p "$HOME/$d"

    cp -a --backup=numbered "$SRC/$d/." "$HOME/$d/"
    rm -rf "$SRC/$d"
    echo "Movido: $d -> $HOME/$d"
done  
