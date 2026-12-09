#!/usr/bin/bash

# Toggle a screen recording: fullscreen output, region, or window. Calling
# again in any mode stops the running recording instead of starting one.

set -u

outdir="${XDG_VIDEOS_DIR:-$HOME/Videos}"

if pkill -INT -x wf-recorder; then
	notify-send -a wf-recorder "Recording stopped" "Saved to $outdir"
	exit 0
fi

mode="${1:-region}"
mkdir -p "$outdir"
file="$outdir/recording-$(date +%Y%m%d-%H%M%S).mp4"

region=""
case "$mode" in
	fullscreen)
		;;
	window)
		id=$(swaymsg -t get_tree -r | jq -r '
			.. | objects
			| select(.type == "window" and (.name // "") != "")
			| "\(.id)\t\(.app_id // .window_properties.class // "unknown") — \(.name)"
		' | rofi -dmenu -i -p 'Record window' | cut -f1) || exit 0

		region=$(swaymsg -t get_tree -r | jq -r --argjson id "$id" '
			[.. | objects | select(.id == $id) | .rect][0]
			| "\(.x),\(.y) \(.width)x\(.height)"
		')
		;;
	region)
		region=$(slurp) || exit 0
		;;
	*)
		exit 0
		;;
esac

notify-send -a wf-recorder "Recording started" "$(basename "$file")"

case "$mode" in
	fullscreen)
		wf-recorder -f "$file"
		;;
	*)
		wf-recorder -g "$region" -f "$file"
		;;
esac
