#!/bin/sh

if makoctl mode 2>/dev/null | grep -qw "do-not-disturb"; then
    printf '{"text":"","class":"dnd"}\n'
else
    printf '{"text":"","class":"normal"}\n'
fi
