#!/usr/bin/env bash
# Waybar notification module state for mako: DND only. Long-running like the
# old swaync-client -swb: refreshes on incoming notifications and mode changes.

set -u

print_state() {
	if makoctl mode 2>/dev/null | grep -q do-not-disturb; then
		alt=dnd-none
	else
		alt=none
	fi
	printf '{"text": "", "alt": "%s"}\n' "$alt"
}

print_state

# mako itself sends no events the bar can read; the dbus calls below are
# enough: every notification is a Notify call, every DND toggle a SetMode.
dbus-monitor --profile --session \
	"type='method_call',path='/org/freedesktop/Notifications',interface='org.freedesktop.Notifications',member='Notify'" \
	"type='method_call',interface='fr.emersion.Mako',member='SetMode'" |
	while read -r _; do
		print_state
	done
