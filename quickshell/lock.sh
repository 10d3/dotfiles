#!/usr/bin/env bash
# ── Lock the session ───────────────────────────────────────
# Runs the quickshell lockscreen (lock.qml) unless one is already up. Called by
# hypridle's lock_cmd and the Super+Escape bind.
#
# A WlSessionLock object has to outlive the session - destroying it reads as the
# lockscreen dying - so a running lock is reused (re-locked over IPC) instead of
# being killed and restarted.
#
# The "already running?" guard lives here, not inline in hypridle.conf: a
# `pgrep -f` pattern on the command line matches its own shell, which would make
# the guard always succeed and the lock never start.
# ──────────────────────────────────────────────────────────
set -euo pipefail

pid="$(pgrep -f "quickshell -p .*lock\.qml" | head -1 || true)"
if [[ -n "$pid" ]]; then
    quickshell ipc --pid "$pid" call lock lock 2>/dev/null && exit 0
fi

exec quickshell -p "${HOME}/.config/quickshell/lock.qml" >>"${HOME}/.cache/lockscreen/lock.log" 2>&1
