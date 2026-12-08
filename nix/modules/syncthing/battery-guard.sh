# shellcheck shell=bash

last_state=""

sync_state() {
    local state active_state
    state=$(busctl --system get-property org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower OnBattery) || return 0
    if [[ "$state" == "$last_state" ]]; then
        return 0
    fi
    last_state="$state"

    active_state=$(systemctl --user show -p ActiveState --value syncthing.service 2>/dev/null || true)

    case "$state" in
    "b true")
        if [[ "$active_state" == "active" || "$active_state" == "activating" || "$active_state" == "reloading" ]]; then
            systemctl --user stop syncthing.service || true
        fi
        ;;
    "b false")
        if systemctl --user is-enabled --quiet syncthing.service 2>/dev/null &&
            [[ "$active_state" != "active" && "$active_state" != "activating" && "$active_state" != "reloading" ]]; then
            systemctl --user start syncthing.service || true
        fi
        ;;
    esac
}

while IFS= read -r line; do
    case "$line" in
    *"The name org.freedesktop.UPower is owned by "* | *"OnBattery"*)
        sync_state
        ;;
    esac
done < <(gdbus monitor --system --dest org.freedesktop.UPower --object-path /org/freedesktop/UPower)
