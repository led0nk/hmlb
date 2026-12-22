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

prev=$(docked && echo y || echo n)
while sleep 2; do
	now=$(docked && echo y || echo n)
	if [ "$now" = y ] && [ "$prev" = n ]; then
		sleep 8
		pkill -x kanshi 2>/dev/null
		systemd-run --user kanshi >/dev/null 2>&1
	fi
	prev=$now
done
