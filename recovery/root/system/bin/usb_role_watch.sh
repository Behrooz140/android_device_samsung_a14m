#!/system/bin/sh
# Follow the Type-C role automatically so OTG storage / keyboard / mouse work
# without pressing Mount -> USB Role (issue #7).
#
# Why this is needed:
#   The bootloader passes usb_notify_layer.usb_restrict=1 on this model.  In
#   drivers/usb/notify/usb_notify.c, reserve_state_check() returns immediately
#   when usb_restrict == 1, *before* it clears booting_delay_sec.  As a result
#   every later VBUS/host event is stored as a "reserve event" and never
#   delivered, so the kernel never calls the MUSB role switch on its own.
#   usb_restrict.sh forces cmode=3 to get adb anyway, which is also what keeps
#   an OTG device from being enumerated.
#
#   The Type-C controller is not affected by usb_restrict.  It detects the OTG
#   adapter (CC attach as source), enables the charger's 5 V boost through
#   extcon (visible as vbus_switch=1), and disables it on detach.  This service
#   mirrors that state into MUSB, which is exactly what the GUI button does:
#
#     vbus 0 -> 1: OTG device attached -> cmode=2 (host) + power cycle + rescan
#     vbus 1 -> 0: OTG device removed  -> cmode=3 (device, adb works again)
#
#   A manual switch is not undone until the cable is replugged, because the
#   loop only acts on a vbus_switch transition.
CMODE=/sys/class/udc/musb-hdrc/device/cmode
VBUS_LIST="/sys/devices/platform/extcon_usb/vbus_switch /sys/class/extcon/extcon0/device/vbus_switch"
LOG=/tmp/usb_role_watch.log

log() {
    echo "usb_role_watch: $*" >> "$LOG"
}

vbus_node() {
    for path in $VBUS_LIST; do
        if [ -r "$path" ]; then
            echo "$path"
            return 0
        fi
    done
    return 1
}

read_vbus() {
    node=$(vbus_node) || {
        echo "?"
        return 1
    }
    cat "$node" 2>/dev/null | tr -d ' \t\r\n'
}

set_vbus() {
    node=$(vbus_node) || return 1
    echo "$1" > "$node" 2>/dev/null
}

rescan_scsi() {
    for scan in /sys/class/scsi_host/host*/scan; do
        [ -w "$scan" ] || continue
        echo "- - -" > "$scan" 2>/dev/null
    done
}

sd_list() {
    cat /proc/partitions 2>/dev/null | awk '$4 ~ /^sd/ {printf " %s", $4}'
}

# Same sequence as `usb_role.sh host`: host role, then a fresh 5 V edge so an
# already-powered stick re-signals connect, then a SCSI rescan.
host_mode() {
    [ -w "$CMODE" ] || return 1
    echo 2 > "$CMODE" 2>/dev/null || return 1
    set_vbus 0
    set_vbus 1
    sleep 1
    rescan_scsi
    i=0
    while [ "$i" -lt 3 ] && ! sd_list | grep -q sd 2>/dev/null; do
        sleep 1
        rescan_scsi
        i=$((i + 1))
    done
    log "host: cmode=$(cat "$CMODE" 2>/dev/null) vbus=$(read_vbus) sd:$(sd_list)"
}

device_mode() {
    [ -w "$CMODE" ] || return 1
    echo 3 > "$CMODE" 2>/dev/null || return 1
    log "device: cmode=$(cat "$CMODE" 2>/dev/null) vbus=$(read_vbus)"
}

# Wait for the kernel to create the nodes.  The Type-C controller may attach a
# stick a couple of seconds after usb_restrict.sh has run, so a late start is
# normal and handled by the initial sync below.
i=0
while [ "$i" -lt 30 ]; do
    if [ -w "$CMODE" ] && vbus_node >/dev/null; then
        break
    fi
    sleep 1
    i=$((i + 1))
done

last=$(read_vbus)
log "started: cmode=$(cat "$CMODE" 2>/dev/null) vbus=$last"

# A stick may already be attached and powered before this service starts.
if [ "$last" = "1" ] && [ "$(cat "$CMODE" 2>/dev/null)" != "2" ]; then
    host_mode
fi

while true; do
    sleep 1
    cur=$(read_vbus)
    [ "$cur" = "$last" ] && continue
    last=$cur
    case "$cur" in
        1)
            host_mode
            ;;
        0)
            # Leave a manual `usb_role.sh auto` (cmode=1) alone.
            if [ "$(cat "$CMODE" 2>/dev/null)" = "2" ]; then
                device_mode
            fi
            ;;
        *)
            log "unexpected vbus value '$cur'"
            ;;
    esac
done
