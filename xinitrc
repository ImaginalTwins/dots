#!/bin/sh
# sesion D-Bus (dunst la necesita)
[ -z "$DBUS_SESSION_BUS_ADDRESS" ] && exec dbus-run-session sh "$0" "$@"

setxkbmap latam
xsetroot -cursor_name left_ptr
xwallpaper --zoom "$HOME/Images/Image6.jpg"

pulseaudio --start
dunst &
dwmstatus &

exec dwm
