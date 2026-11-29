
#!/bin/sh

dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE

if command -v hyprpolkitagent >/dev/null 2>&1; then
    hyprpolkitagent &
elif command -v lxqt-policykit-agent >/dev/null 2>&1; then
    lxqt-policykit-agent &
fi

if command -v pipewire >/dev/null 2>&1; then
    pipewire &
fi

if command -v pulseaudio >/dev/null 2>&1; then
    pulseaudio --start
fi

if command -v waybar >/dev/null 2>&1; then
    waybar &
fi

if command -v mako >/dev/null 2>&1; then
    mako &
fi

if command -v swaybg >/dev/null 2>&1 && [ -f "$HOME/Images/1.png" ]; then
    swaybg -o '*' -i "$HOME/Images/1.png" -m fill &
fi

wait

