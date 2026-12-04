#!/bin/sh
APPLY=0
[ "$1" = "--aplicar" ] && APPLY=1

die() { echo "$*" >&2; exit 1; }
command -v xbps-remove >/dev/null 2>&1 || die "Este script es solo para Void Linux"
[ "$(id -u)" -ne 0 ] || die "No ejecutar como root"
[ $APPLY -eq 0 ] || [ -z "$WAYLAND_DISPLAY" ] || die "Estas dentro de Wayland: ejecutalo desde dwm o una TTY"

ask() { printf '%s [s/N] ' "$1"; read -r r || return 1; [ "$r" = s ] || [ "$r" = S ]; }
installed() { xbps-query "$1" >/dev/null 2>&1; }

KEEP="base-devel git libX11-devel libXft-devel libXinerama-devel freetype-devel
fontconfig-devel xorg-minimal xorg-server xinit xauth xf86-input-libinput xsetroot
setxkbmap alacritty dunst xwallpaper scrot xclip pcmanfm gvfs mesa-dri dbus elogind seatd
pulseaudio pulseaudio-utils ripgrep curl xz sudo"

OLD="Thunar river Waybar tofi mako swaybg grim slurp wl-clipboard swaylock swayidle kanshi
wlsunset wlr-randr foot xdg-desktop-portal-wlr xorg-server-xwayland lxsession playerctl
alsa-pipewire libjack-pipewire wireplumber pipewire"

echo "== Paquetes del entorno anterior instalados"
found=""
for p in $OLD; do installed "$p" && { echo "  $p"; found="$found $p"; }; done
[ -n "$found" ] || echo "  ninguno"

if [ $APPLY -eq 1 ]; then
    echo "== Protegiendo los paquetes del entorno nuevo"
    for p in $KEEP; do installed "$p" && sudo xbps-pkgdb -m manual "$p"; done
    for p in $found; do
        installed "$p" || continue
        echo
        echo "-- $p (revisa la lista antes de confirmar)"
        sudo xbps-remove -R "$p" || echo "   $p se conserva"
    done
    echo
    ask "Revisar y quitar dependencias huerfanas?" && sudo xbps-remove -o
    ask "Borrar la cache de paquetes viejos?" && sudo xbps-remove -O
    if command -v vkpurge >/dev/null 2>&1 && [ -n "$(vkpurge list)" ]; then
        echo "Kernels viejos:"; vkpurge list
        ask "Borrarlos? (el kernel en uso se conserva)" && sudo vkpurge rm all
    fi
fi

echo
echo "== Configuraciones viejas"
BACKUP="$HOME/respaldo-wayland-$(date +%Y%m%d-%H%M%S)"
for d in river wideriver waybar tofi mako swaylock kanshi foot xdg-desktop-portal-wlr; do
    c="$HOME/.config/$d"
    [ -e "$c" ] || continue
    echo "  $c"
    if [ $APPLY -eq 1 ] && ask "  Moverla a $BACKUP?"; then
        mkdir -p "$BACKUP" && mv "$c" "$BACKUP/"
    fi
done

echo
echo "== Para revisar a mano (no se toca)"
w=$(command -v wideriver) && echo "  wideriver instalado fuera de xbps: $w  (borralo con: sudo rm $w)"
grep -nE 'WAYLAND|wayland|river|MOZ_ENABLE|XDG_CURRENT_DESKTOP|pipewire' \
    "$HOME/.profile" "$HOME/.bash_profile" "$HOME/.bashrc" "$HOME/.zprofile" "$HOME/.zshrc" \
    "$HOME/.xinitrc" /etc/environment 2>/dev/null | sed 's/^/  /'
ls -d /etc/pipewire "$HOME/.config/pipewire" "$HOME/.config/autostart" 2>/dev/null | sed 's/^/  /'

echo
echo "== Paquetes que instalaste vos (quita los que no uses con: sudo xbps-remove -R nombre)"
xbps-query -m | sed 's/^/  /'

[ $APPLY -eq 1 ] || { echo; echo "No se cambio nada. Para limpiar: $0 --aplicar"; }
