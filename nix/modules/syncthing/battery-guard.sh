# shellcheck shell=bash

last_state=""

sync_state() {
    local state active_state
    # UPower can report AC when a USB-C port stays online during discharge.
    state=$(run-on-bat echo battery)
    if [[ -z "$state" ]]; then
        state=$(run-on-ac echo ac)
    fi
    if [[ "$state" == "$last_state" ]]; then
        return 0
    fi
    last_state="$state"

    active_state=$(systemctl --user show -p ActiveState --value syncthing.service 2>/dev/null || true)

    case "$state" in
    battery)
        if [[ "$active_state" == "active" || "$active_state" == "activating" || "$active_state" == "reloading" ]]; then
            systemctl --user stop syncthing.service || true
        fi
        ;;
    ac)
        if systemctl --user is-enabled --quiet syncthing.service 2>/dev/null &&
            [[ "$active_state" != "active" && "$active_state" != "activating" && "$active_state" != "reloading" ]]; then
            systemctl --user start syncthing.service || true
        fi
        ;;
    esac
}

sync_state
while IFS= read -r line; do
    if [[ "$line" == UDEV*'['* ]]; then
        sync_state
    fi
done < <(udevadm monitor --udev --subsystem-match=power_supply)
