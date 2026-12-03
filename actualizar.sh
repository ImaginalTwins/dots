#!/bin/sh
# Recompila e instala dwm y dmenu cuando cambia su config.h, y actualiza los scripts de bin/.
# Uso: ./actualizar.sh [-f]     -f: recompila todo y pisa cambios hechos en ~/.local/src
DIR=$(cd "$(dirname "$0")" && pwd)
SRC=${SRC:-$HOME/.local/src}
BIN=${BIN:-/usr/local/bin}
force=0
[ "$1" = "-f" ] && force=1
fail=0
changed=0

for p in dwm dmenu; do
    new="$DIR/$p/config.h"
    cur="$SRC/$p/config.h"
    ok="$SRC/$p/.config.instalado"   # ultima config compilada e instalada

    if [ ! -f "$new" ] || [ ! -d "$SRC/$p" ]; then
        echo "$p: falta $new o $SRC/$p (ejecuta install.sh primero)"
        fail=1; continue
    fi
    if [ $force -eq 0 ] && cmp -s "$new" "$ok"; then
        echo "$p: sin cambios"
        cmp -s "$cur" "$ok" || echo "     Aviso: $cur fue editado a mano y no se compilo; edita $new."
        continue
    fi
    if [ $force -eq 0 ] && [ -f "$cur" ] && ! cmp -s "$new" "$cur" && [ "$cur" -nt "$new" ]; then
        echo "$p: $cur es mas nuevo y distinto a $new."
        echo "     Copialo a $new para conservarlo, o usa -f para pisarlo."
        fail=1; continue
    fi

    [ ! -f "$cur" ] || cp -p "$cur" "$cur.bak"
    cp -p "$new" "$cur"
    if make -C "$SRC/$p" clean all && sudo make -C "$SRC/$p" install; then
        cp -p "$new" "$ok"
        echo "$p: actualizado"
        changed=1
    else
        [ ! -f "$cur.bak" ] || cp -p "$cur.bak" "$cur"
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

[ $changed -eq 0 ] || echo "Reinicia la sesion (Super+Shift+Q y startx) para aplicar los cambios."
exit $fail
