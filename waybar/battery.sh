
#!/usr/bin/env bash

# ------------------------------
# Waybar Battery + TLP Status
# ------------------------------

# Paths
BAT="/sys/class/power_supply/BAT1"

# ------------------------------
# Handle click argument to toggle TLP profile
# ------------------------------
# Clicking the icon will toggle between BATTERY (power saving) and PERFORMANCE (full power)
if [[ "$1" == "toggle" ]]; then
    # Check current TLP mode
    MODE=$(cat /sys/class/power_supply/BAT1/status 2>/dev/null)
    if [[ "$MODE" == "Charging" ]]; then
        # On AC, force full performance
        sudo tlp fullperformance
    else
        # On battery, force power save
        sudo tlp bat
    fi
    exit 0
fi

# ------------------------------
# Read battery info
# ------------------------------
if [ ! -d "$BAT" ]; then
    echo " TLP"
    exit
fi

CAP=$(cat "$BAT/capacity")
STAT=$(cat "$BAT/status")

# ------------------------------
# Determine battery icon
# ------------------------------
if [[ "$STAT" == "Charging" ]]; then
    ICON=""
    PROFILE="AC"
else
    PROFILE="BAT"
    if (( CAP <= 15 )); then
        ICON=""
    elif (( CAP <= 35 )); then
        ICON=""
    elif (( CAP <= 60 )); then
        ICON=""
    elif (( CAP <= 85 )); then
        ICON=""
    else
        ICON=""
    fi
fi

# ------------------------------
# Time remaining (optional)
# ------------------------------
TIME=$(upower -i $(upower -e | grep BAT | head -n1) \
       | awk '/time to empty/ {print $4,$5}' \
       | tr -d '\n')

# ------------------------------
# Output
# ------------------------------
if [[ -n "$TIME" && "$TIME" != "unknown" ]]; then
    echo "$ICON $CAP% ($TIME) · $PROFILE"
else
    echo "$ICON $CAP% · $PROFILE"
fi
