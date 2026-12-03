#!/bin/sh
setxkbmap latam
xwallpaper --zoom "$HOME/Images/Image6.jpg"
dunst &
pulseaudio --start
stalonetray &
~/.local/bin/dwm-bar.sh &

exec dwm
