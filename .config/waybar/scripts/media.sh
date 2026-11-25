
#!/bin/sh

PLAYER="$(playerctl -l 2>/dev/null | grep -iE 'brave|chromium|chrome' | head -n 1)"

if [ -z "$PLAYER" ]; then
    if [ "$1" = "status" ]; then
        printf ' Sin reproducción\n'
    fi
    exit 0
fi

case "$1" in
    prev)
        playerctl -p "$PLAYER" previous
        ;;
    next)
        playerctl -p "$PLAYER" next
        ;;
    toggle)
        playerctl -p "$PLAYER" play-pause
        ;;
    status)
        STATUS="$(playerctl -p "$PLAYER" status 2>/dev/null)"
        INFO="$(playerctl -p "$PLAYER" metadata \
            --format '{{title}} — {{artist}}' 2>/dev/null)"

        [ -n "$INFO" ] || INFO="Sin reproducción"

        if [ "$STATUS" = "Playing" ]; then
            ICON=""
        else
            ICON=""
        fi

        printf ' %s %s\n' "$ICON" "$INFO"
        ;;
esac
