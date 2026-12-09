#!/bin/bash
# Capture menu: pick a mode, then take the shot. Recording opens a second
# menu with the same geometry options as the screenshots. Exits on Escape.

set -u

choice=$(printf 'Fullscreen\nRegion\nWindow\nRecording' \
    | rofi -dmenu -i -p 'Capture')

case "$choice" in
    Fullscreen) grimshot --notify save output ;;
    Region)     grimshot save area - | swappy -f - ;;
    Window)     grimshot --notify save window ;;
    Recording)
        mode=$(printf 'Fullscreen\nRegion\nWindow\nStop' \
            | rofi -dmenu -i -p 'Recording')
        case "$mode" in
            Fullscreen) "$HOME/.config/sway/scripts/record.sh" fullscreen ;;
            Region)     "$HOME/.config/sway/scripts/record.sh" region ;;
            Window)     "$HOME/.config/sway/scripts/record.sh" window ;;
            Stop)       "$HOME/.config/sway/scripts/record.sh" stop ;;
        esac
        ;;
esac
