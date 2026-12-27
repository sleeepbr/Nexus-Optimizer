set -eu
case "$1" in
 current) powerprofilesctl get ;;
 list) powerprofilesctl list ;;
 set) case "$2" in balanced|power-saver|performance) powerprofilesctl set "$2";; *) exit 1;; esac ;;
 gpu)
   for dev in /sys/class/drm/card[0-9]*/device; do
     [[ -f "$dev/vendor" ]] || continue
     lspci -s "$(basename "$(readlink -f "$dev")")" || echo ""
     basename "$(readlink -f "$dev/driver")"
     cat "$dev/gpu_busy_percent" 2>/dev/null || echo ""
     cat "$dev/mem_info_vram_used" 2>/dev/null || echo ""
     break
   done ;;
 *) exit 1 ;;
esac
