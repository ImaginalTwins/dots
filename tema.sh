TEMA_FILE="$HOME/.config/dwm-tema"
TEMAS="gruvbox tokyonight rose-pine"

tema_actual() {
    t=$(cat "$TEMA_FILE" 2>/dev/null) || t=
    [ -n "$t" ] && [ -f "$DIR/temas/$t.sh" ] || t=gruvbox
    echo "$t"
}

elegir_tema() {
    TEMA=$1
    if [ -z "$TEMA" ]; then
        actual=$(tema_actual)
        echo "Colorscheme:"
        i=1
        for t in $TEMAS; do
            echo "  $i) $t"
            i=$((i + 1))
        done
        printf 'Elige [Enter = %s]: ' "$actual"
        read -r r || r=
        case $r in
            "") TEMA=$actual ;;
            1) TEMA=gruvbox ;;
            2) TEMA=tokyonight ;;
            3) TEMA=rose-pine ;;
            *) TEMA=$r ;;
        esac
    fi
    [ -f "$DIR/temas/$TEMA.sh" ] || { echo "Tema desconocido: $TEMA (opciones: $TEMAS)" >&2; exit 1; }
    . "$DIR/temas/$TEMA.sh"
}

generar_headers() {
    cat > "$DIR/dwm/theme.h.tmp" <<EOF
static const char *colors[][3]      = {
	[SchemeNorm] = { "$MUTED", "$BG", "$BORDER" },
	[SchemeSel]  = { "$BG", "$ACCENT", "$FOCUS" },
};
EOF
    cat > "$DIR/dmenu/theme.h.tmp" <<EOF
static const char *colors[SchemeLast][2] = {
	[SchemeNorm] = { "$FG", "$BG" },
	[SchemeSel] = { "$BG", "$ACCENT" },
	[SchemeOut] = { "$BG", "$OUT" },
};
EOF
    for p in dwm dmenu; do
        if cmp -s "$DIR/$p/theme.h.tmp" "$DIR/$p/theme.h"; then
            rm "$DIR/$p/theme.h.tmp"
        else
            mv "$DIR/$p/theme.h.tmp" "$DIR/$p/theme.h"
        fi
    done
}

put() {
    cmp -s "$1" "$2" && return 0
    [ ! -e "$2" ] || cp "$2" "$2.bak"
    cp "$1" "$2"
}

aplicar_tema() {
    tmp=$(mktemp -d)
    mkdir -p "$HOME/.config/dunst" "$HOME/.config/alacritty"

    sed -e "s/@BG@/$BG/g" -e "s/@FG@/$FG/g" -e "s/@MUTED@/$MUTED/g" \
        -e "s/@BORDER@/$BORDER/g" -e "s/@ACCENT@/$ACCENT/g" -e "s/@CRIT@/$CRIT/g" \
        "$DIR/home/dunstrc" > "$tmp/dunstrc"
    put "$tmp/dunstrc" "$HOME/.config/dunst/dunstrc"

    {
        cat "$DIR/home/alacritty.toml"
        cat <<EOF

[colors.primary]
background = "$BG"
foreground = "$FG"

[colors.cursor]
text = "$BG"
cursor = "$FG"

[colors.selection]
text = "$FG"
background = "$SEL"

[colors.normal]
black = "$C0"
red = "$C1"
green = "$C2"
yellow = "$C3"
blue = "$C4"
magenta = "$C5"
cyan = "$C6"
white = "$C7"

[colors.bright]
black = "$B0"
red = "$B1"
green = "$B2"
yellow = "$B3"
blue = "$B4"
magenta = "$B5"
cyan = "$B6"
white = "$B7"
EOF
    } > "$tmp/alacritty.toml"
    put "$tmp/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
    rm -rf "$tmp"

    chadrc="$HOME/.config/nvim/lua/chadrc.lua"
    if [ -f "$chadrc" ]; then
        sed -i "s/^\([[:space:]]*theme = \)\"[^\"]*\"/\1\"$NVIM\"/" "$chadrc"
        nvim --headless "+lua require('base46').load_all_highlights()" +qa >/dev/null 2>&1 ||
            echo "Aviso: en nvim usa Espacio+t+h para elegir $NVIM"
    fi

    mkdir -p "$HOME/.config"
    echo "$TEMA" > "$TEMA_FILE"
    echo "Tema aplicado: $TEMA"
}
