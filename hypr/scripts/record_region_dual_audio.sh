#!/bin/bash

export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
export DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-"unix:path=/run/user/$(id -u)/bus"}

OUTPUT_DIR="$HOME/Videos"
mkdir -p "$OUTPUT_DIR"
PIDFILE="/tmp/gpu-screen-recorder.pid"

# ─── Stop recording if already running ──────────────────
if [ -f "$PIDFILE" ]; then
    PID=$(cat "$PIDFILE" 2>/dev/null)
    if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
        kill -SIGINT "$PID" 2>/dev/null
        rm -f "$PIDFILE"
        notify-send "Screen Recorder" "Region recording saved."
        exit 0
    else
        rm -f "$PIDFILE"
    fi
fi

if pidof gpu-screen-recorder >/dev/null; then
    killall -SIGINT gpu-screen-recorder 2>/dev/null
    rm -f "$PIDFILE"
    notify-send "Screen Recorder" "Region recording saved."
    exit 0
fi

# ─── Start new recording ─────────────────────────────────
OUTPUT_FILE="$OUTPUT_DIR/crop_dual_$(date +%Y-%m-%d_%H-%M-%S).mp4"

notify-send "Screen Recorder" "Select a region to record..."
REGION=$(slurp -f "%wx%h+%x+%y")
[ -z "$REGION" ] && { notify-send "Screen Recorder" "Canceled."; exit 1; }

notify-send "Screen Recorder" "Recording selected region + system + mic..."
# Use | to mix system audio and mic into a single audio track audible in all players
gpu-screen-recorder \
    -w "$REGION" \
    -c mp4 \
    -q ultra \
    -a "default_output|default_input" \
    -o "$OUTPUT_FILE" &

REC_PID=$!
echo "$REC_PID" > "$PIDFILE"

# Verify recorder started successfully
sleep 0.5
if ! kill -0 "$REC_PID" 2>/dev/null; then
    wait "$REC_PID"
    EXIT_CODE=$?
    rm -f "$PIDFILE"
    notify-send -u critical "Screen Recorder" "Recording failed to start (exit code $EXIT_CODE)."
    exit 1
fi

wait "$REC_PID"
rm -f "$PIDFILE"
