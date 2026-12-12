#!/usr/bin/env bash
# ── SwayNC live-reload watcher ────────────────────────────
# Watch config files and hot-reload SwayNC on every save,
# so you SEE your edits immediately.
#
# Usage:
#   ~/.config/swaync/live.sh              # edit style.css / config.json directly
#   ~/.config/swaync/live.sh --template   # edit the wallust template; re-render + reload
#
# Stop with Ctrl-C. Run it in a spare terminal or as a background job.
# ──────────────────────────────────────────────────────────
set -uo pipefail

SWAYNC_DIR="$HOME/.config/swaync"
CSS="$SWAYNC_DIR/style.css"
CONF="$SWAYNC_DIR/config.json"
TEMPLATE="$HOME/.config/wallust/templates/swaync.css"
THEME_JSON="$HOME/.config/wallust/themes/golden-hour.json"
INTERVAL=0.3

hash_of() { sha1sum "$1" 2>/dev/null | cut -d' ' -f1; }

reload_css() {
  if swaync-client --reload-css 2>/dev/null; then
    echo "  ✓ css reloaded  $(date +%T)"
  elif pkill -USR1 swaync 2>/dev/null; then
    echo "  ✓ reloaded via USR1  $(date +%T)"
  else
    echo "  ⚠ swaync not responding — is it running?"
  fi
}

reload_conf() {
  swaync-client --reload-config 2>/dev/null \
    && echo "  ✓ config reloaded  $(date +%T)" \
    || echo "  ⚠ config reload failed"
}

if [[ "${1:-}" == "--template" ]]; then
  echo "Watching TEMPLATE → re-render + reload: $TEMPLATE"
  echo "(edits here survive theme changes; style.css is regenerated)"
  prev=$(hash_of "$TEMPLATE")
  while true; do
    cur=$(hash_of "$TEMPLATE")
    if [[ "$cur" != "$prev" ]]; then
      # NOTE: deliberately NOT running `wallust` here — a full wallust run
      # regenerates every template, including hyprland.lua, and would wipe the
      # hand-tuned live config. The swaync template has no color placeholders,
      # so a straight copy is the correct render.
      cp "$TEMPLATE" "$CSS"
      reload_css
      prev=$cur
    fi
    sleep "$INTERVAL"
  done
else
  echo "Watching GENERATED files — edit style.css / config.json directly."
  echo "  css : $CSS"
  echo "  conf: $CONF"
  echo "(note: style.css is overwritten on the next wallust/theme change)"
  prevCss=$(hash_of "$CSS"); prevConf=$(hash_of "$CONF")
  while true; do
    curCss=$(hash_of "$CSS")
    if [[ "$curCss" != "$prevCss" ]]; then reload_css; prevCss=$curCss; fi
    curConf=$(hash_of "$CONF")
    if [[ "$curConf" != "$prevConf" ]]; then reload_conf; prevConf=$curConf; fi
    sleep "$INTERVAL"
  done
fi
