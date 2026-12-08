
#!/usr/bin/env bash

IFACE="wlan0"
LOGDIR="${XDG_STATE_HOME:-$HOME/.local/state}/wifi-watch"
LOG="$LOGDIR/events.log"

umask 077
mkdir -p "$LOGDIR"

previous=""
counter=0

snapshot() {
    {
        echo
        echo "========================================"
        date --iso-8601=seconds
        echo "========================================"

        echo "=== Wi-Fi radio ==="
        nmcli radio wifi

        echo "=== Devices ==="
        nmcli -t -f DEVICE,TYPE,STATE device status

        echo "=== RFKill ==="
        rfkill list wifi 2>&1

        echo "=== Power saving ==="
        iw dev "$IFACE" get power_save 2>&1

        echo "=== Kernel messages ==="
        journalctl -b -k --since '-8 minutes' \
            --no-pager -o short-iso 2>&1 |
            grep -Ei \
            'mt79|mt76|firmware|wlp1s0|D3cold|pci|suspend|resume|permission|journal' |
            tail -80

        echo "=== NetworkManager ==="
        journalctl -b -u NetworkManager \
            --since '-8 minutes' \
            --no-pager -o short-iso 2>&1 |
            grep -Ei \
            'wifi|wireless|wlp1s0|disconnect|supplicant|state change|permission|journal' |
            tail -80

    } >> "$LOG"
}

echo "Wi-Fi monitoring started: $(date)" >> "$LOG"

while true; do
    state="$(nmcli -g GENERAL.STATE \
        device show "$IFACE" 2>&1)"
    radio="$(nmcli radio wifi 2>&1)"

    current="$state|$radio"

    if [[ "$current" != "$previous" ]] ||
       (( counter % 30 == 0 )); then

        snapshot
        previous="$current"

    fi

    if [[ -f "$LOG" ]] &&
       (( $(stat -c%s "$LOG") > 10485760 )); then
        mv "$LOG" "$LOG.old"
    fi

    ((counter++))
    sleep 10
done
