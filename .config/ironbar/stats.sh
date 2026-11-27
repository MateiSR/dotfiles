#!/bin/sh
# One stat per call for ironbar labels: cpu | ram | gpu print the bar text (Pango markup),
# cpu-tip | ram-tip | gpu-tip print the hover details.
# GPU is the amdgpu card with the most VRAM; without one the gpu modes print nothing.

icon() {
	printf "<span alpha='55%%'>%s</span>" "$1"
}

gib() {
	awk -v n="$1" -v unit="$2" 'BEGIN {printf "%.1f", n / unit}'
}

cpu_ticks() {
	read -r _ u n s i w q sq st _ </proc/stat
	echo "$((u + n + s + i + w + q + sq + st)) $((i + w))"
}

meminfo() {
	awk -v key="$1:" '$1 == key {print $2}' /proc/meminfo
}

gpu=
vram_total=0
for dev in /sys/class/drm/card*/device; do
	read -r total 2>/dev/null <"$dev/mem_info_vram_total" || continue
	[ "$total" -gt "$vram_total" ] && vram_total=$total gpu=$dev
done

case $1 in
cpu)
	set -- $(cpu_ticks)
	sleep 1
	set -- "$@" $(cpu_ticks)
	echo "$(icon ) $((100 * ($3 - $1 - $4 + $2) / ($3 - $1)))%"
	;;
cpu-tip)
	sed -n 's/^model name\s*: //p' /proc/cpuinfo | head -n 1
	for h in /sys/class/hwmon/hwmon*; do
		read -r name <"$h/name"
		[ "$name" = k10temp ] || [ "$name" = coretemp ] || continue
		printf '%s°C · ' $(($(cat "$h/temp1_input") / 1000))
		break
	done
	echo "load $(cut -d' ' -f1-3 /proc/loadavg)"
	;;
ram)
	echo "$(icon )  $(gib $(($(meminfo MemTotal) - $(meminfo MemAvailable))) 1048576)G"
	;;
ram-tip)
	echo "$(gib $(($(meminfo MemTotal) - $(meminfo MemAvailable))) 1048576) of $(gib "$(meminfo MemTotal)" 1048576) GiB used"
	echo "Swap $(gib $(($(meminfo SwapTotal) - $(meminfo SwapFree))) 1048576) of $(gib "$(meminfo SwapTotal)" 1048576) GiB"
	;;
gpu)
	[ -n "$gpu" ] || exit 0
	echo "$(icon 󰢮) $(gib "$(cat "$gpu/mem_info_vram_used")" 1073741824)G"
	;;
gpu-tip)
	[ -n "$gpu" ] || exit 0
	echo "VRAM $(gib "$(cat "$gpu/mem_info_vram_used")" 1073741824) of $(gib "$vram_total" 1073741824) GiB"
	echo "Load $(cat "$gpu/gpu_busy_percent")% · $(($(cat "$gpu"/hwmon/hwmon*/temp1_input) / 1000))°C · $(($(cat "$gpu"/hwmon/hwmon*/power1_average) / 1000000)) W"
	;;
esac
