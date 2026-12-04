#!/bin/sh
DIR=$(cd "$(dirname "$0")" && pwd)
SRC=${SRC:-$HOME/.local/src}
BIN=${BIN:-/usr/local/bin}
force=0
[ "$1" = "-f" ] && { force=1; shift; }
fail=0
changed=0

. "$DIR/tema.sh"
anterior=$(cat "$TEMA_FILE" 2>/dev/null)
elegir_tema "$1"
generar_headers

for p in dwm dmenu; do
    src="$SRC/$p"
    cur="$src/config.h"
    ok="$src/.config.instalado"
    new="$DIR/$p/config.h"

    if [ ! -f "$new" ] || [ ! -d "$src" ]; then
        echo "$p: falta $new o $src (ejecuta install.sh primero)"
        fail=1; continue
    fi
    if [ $force -eq 0 ] && cat "$new" "$DIR/$p/theme.h" | cmp -s - "$ok"; then
        echo "$p: sin cambios"
        continue
    fi
    if [ $force -eq 0 ] && [ -f "$cur" ] && ! cmp -s "$new" "$cur" && [ "$cur" -nt "$new" ]; then
        echo "$p: $cur es mas nuevo y distinto a $new."
        echo "     Copialo a $new para conservarlo, o usa -f para pisarlo."
        fail=1; continue
    fi

    for f in config.h theme.h; do
        rm -f "$src/$f.bak"
        [ ! -f "$src/$f" ] || cp -p "$src/$f" "$src/$f.bak"
        cp -p "$DIR/$p/$f" "$src/$f"
    done
    if make -C "$src" clean all && sudo make -C "$src" install; then
        cat "$new" "$DIR/$p/theme.h" > "$ok"
        echo "$p: actualizado"
        changed=1
    else
        for f in config.h theme.h; do
            [ ! -f "$src/$f.bak" ] || cp -p "$src/$f.bak" "$src/$f"
        done
        echo "$p: ERROR al compilar o instalar; se restauro la config anterior"
        fail=1
    fi
done

for f in "$DIR"/bin/*; do
    [ -f "$f" ] || continue
    name=${f##*/}
    cmp -s "$f" "$BIN/$name" && continue
    if sudo install -m755 "$f" "$BIN/$name"; then
        echo "$name: actualizado"
        changed=1
    else
        fail=1
    fi
done

if [ $fail -eq 0 ]; then
    aplicar_tema
    [ "$anterior" = "$TEMA" ] || changed=1
fi

[ $changed -eq 0 ] || echo "Reinicia la sesion (Super+Shift+Q y startx) para aplicar los cambios."
exit $fail
