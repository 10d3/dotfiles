#!/bin/bash

export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
export DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-"unix:path=/run/user/$(id -u)/bus"}

# --- Configuration ---
OUTPUT_DIR="$HOME/Videos/Screencasts"
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
FILENAME="$OUTPUT_DIR/screencast-$DATE.mp4"
PIDFILE="/tmp/gpu-screen-recorder.pid"

# --- Toggle Logic ---

if [ -f "$PIDFILE" ]; then
    PID=$(cat "$PIDFILE" 2>/dev/null)
    if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
        kill -SIGINT "$PID" 2>/dev/null
        rm -f "$PIDFILE"
        notify-send -t 3000 "Screen Recorder 🔴" "Recording stopped."
        exit 0
    else
        rm -f "$PIDFILE"
    fi
fi

if pidof gpu-screen-recorder >/dev/null; then
    killall -SIGINT gpu-screen-recorder 2>/dev/null
    rm -f "$PIDFILE"
    notify-send -t 3000 "Screen Recorder 🔴" "Recording stopped."
    exit 0
elif pidof wf-recorder >/dev/null; then
    killall -SIGINT wf-recorder 2>/dev/null
    notify-send -t 3000 "Screen Recorder 🔴" "Recording stopped."
    exit 0
fi

# Clean up stale PID file
rm -f "$PIDFILE"

# --- Start Recording ---
mkdir -p "$OUTPUT_DIR"

notify-send -t 3000 "Screen Recorder" "Select area to record..."

if command -v gpu-screen-recorder >/dev/null 2>&1; then
    REGION=$(slurp -f "%wx%h+%x+%y")
    [ -z "$REGION" ] && { notify-send -t 3000 "Screen Recorder" "Recording canceled."; exit 1; }

    notify-send -t 3000 "Screen Recorder 🟢" "Recording started."
    gpu-screen-recorder \
        -w "$REGION" \
        -c mp4 \
        -q ultra \
        -a "$(pactl get-default-sink).monitor" \
        -o "$FILENAME" &

    REC_PID=$!
    echo "$REC_PID" > "$PIDFILE"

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
elif command -v wf-recorder >/dev/null 2>&1; then
    REGION=$(slurp)
    [ -z "$REGION" ] && { notify-send -t 3000 "Screen Recorder" "Recording canceled."; exit 1; }

    notify-send -t 3000 "Screen Recorder 🟢" "Recording started."
    wf-recorder -g "$REGION" --audio -f "$FILENAME" &
else
    notify-send -u critical "Screen Recorder" "Neither gpu-screen-recorder nor wf-recorder is installed."
    exit 1
fi
