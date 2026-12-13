#!/usr/bin/env bash
# lock the session with the quickshell lockscreen (lock.qml). called by
# hypridle's lock_cmd and the Super+Escape bind.
#
# a WlSessionLock has to outlive the session (destroying it reads as the
# lockscreen dying), so if one is already running we re-lock it over IPC
# instead of killing and restarting it.
#
# the "already running" check lives here rather than inline in hypridle.conf
# because a pgrep -f pattern on the command line matches its own shell, which
# would make the guard always pass and the lock never start.
set -euo pipefail

pid="$(pgrep -f "quickshell -p .*lock\.qml" | head -1 || true)"
if [[ -n "$pid" ]]; then
    quickshell ipc --pid "$pid" call lock lock 2>/dev/null && exit 0
fi

exec quickshell -p "${HOME}/.config/quickshell/lock.qml" >>"${HOME}/.cache/lockscreen/lock.log" 2>&1
