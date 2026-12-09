#!/usr/bin/bash

# Lid close: suspend, unless other outputs are active (docked setup) - then
# only blank the laptop panel, as the old bindswitch did.

set -u

if [ "$(swaymsg -t get_outputs -r | jq '[.[] | select(.active and .name != "eDP-1")] | length')" -gt 0 ]; then
	swaymsg "output eDP-1 disable"
	exit 0
fi

systemctl suspend
