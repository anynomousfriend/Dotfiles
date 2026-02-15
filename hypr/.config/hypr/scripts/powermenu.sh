#!/bin/bash

# Power menu script using wofi

options="Logout\nShutdown\nRestart\nSuspend"

chosen=$(echo -e "$options" | wofi --dmenu --prompt "Power Menu" --width 250 --height 200)

case $chosen in
    Logout)
        hyprctl dispatch exit
        ;;
    Shutdown)
        systemctl poweroff
        ;;
    Restart)
        systemctl reboot
        ;;
    Suspend)
        systemctl suspend
        ;;
esac
