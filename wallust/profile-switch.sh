#!/usr/bin/env bash
# profile-switch.sh — toggle the Quickshell profile picker (`pages/ProfilesPage.qml`).
set -euo pipefail

exec quickshell ipc call profiles toggle
