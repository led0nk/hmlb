#!/usr/bin/bash

# Lid close: dock -> blank laptop panel, suspend only undocked. shortcut: dock
# match is Lenovo 40AY/USB-C Dock only, widen the grep if the dock changes.

set -u

for p in /sys/bus/usb/devices/*/product; do
	grep -qi 'usb-c dock\|40AY' "$p" 2>/dev/null && { swaymsg "output eDP-1 disable"; exit 0; }
done

systemctl suspend
