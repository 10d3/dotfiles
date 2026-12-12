#!/bin/bash
# Output: brightness% and a matching icon
BRIGHT=$(brightnessctl -m | cut -d, -f4 | tr -d '%')
ICON=""   # sun icon

if [[ $BRIGHT -lt 40 ]]; then
    ICON=""   # moon/dim icon
fi

echo "${BRIGHT}% ${ICON}"
