#!/bin/bash

# Get DND status from swaync
DND_STATUS=$(swaync-client -D)

if [ "$DND_STATUS" = "true" ]; then
    echo '{"text":"󰂛","tooltip":"Do Not Disturb: ON","class":"active"}'
else
    echo '{"text":"󰂚","tooltip":"Do Not Disturb: OFF","class":"inactive"}'
fi
