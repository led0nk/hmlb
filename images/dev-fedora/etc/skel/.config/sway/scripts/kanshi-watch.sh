#!/usr/bin/bash

# Restart kanshi 8s after the dock attaches: kanshi's first apply races the
# amdgpu MST settle and gets lost. Poll the dock device, not sway output
# events: kanshi's own applies emit those, which livelocks a restart loop.

set -u

docked() {
	for p in /sys/bus/usb/devices/*/product; do
		grep -qi 'usb-c dock\|40AY' "$p" 2>/dev/null && return 0
	done
	return 1
}

prev=""
while sleep 2; do
	now=$(docked && echo y || echo n)
	if [ "$now" = y ] && [ "$prev" != y ]; then
		sleep 8
		# MST heads can stay off after the settle (kanshi's enable silently
		# fails); enable them so kanshi re-applies onto a fresh head
		swaymsg -t get_outputs -r | jq -r '.[] | select(.name != "eDP-1" and (.modes | length > 0) and .current_mode == null) | .name' |
			while read -r o; do swaymsg "output $o enable" >/dev/null 2>&1; done
		pkill -x kanshi 2>/dev/null
		systemd-run --user kanshi >/dev/null 2>&1
	fi
	prev=$now
done
