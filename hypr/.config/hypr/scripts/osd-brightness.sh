#!/bin/bash

# OSD Brightness Control using swayosd
# Usage: osd-brightness.sh [up|down]

case "$1" in
    up)
        swayosd-client --brightness raise
        ;;
    down)
        swayosd-client --brightness lower
        ;;
    *)
        echo "Usage: $0 {up|down}"
        exit 1
        ;;
esac
