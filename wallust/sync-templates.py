#!/usr/bin/env python3
"""Sync wallust templates FROM the live configs.

Convention: each app config is its own SOURCE OF TRUTH. wallust templates are
derived artifacts. After you edit any config, run this to regenerate its
template so a later `apply.sh` / `wallust` run won't revert your change.

  1. snapshots configs + templates
  2. rewrites each template = its live config, colours -> placeholders
  3. VERIFIES by rendering with wallust and diffing every config; if anything
     differs it restores and exits non-zero (so it can never silently corrupt)

Usage:  sync-templates.py [theme-name]      (default: the last applied theme)
"""
import json
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

HOME = Path.home()
WAL = HOME / ".config/wallust"
TPL = WAL / "templates"
CACHE = HOME / ".cache/wallust"

# (template file, live config)  -- keep in step with wallust.toml
PAIRS = [
    ("waybar.css",      HOME / ".config/waybar/style.css"),
    ("hyprland.lua",    HOME / ".config/hypr/hyprland.lua"),
    ("kitty.conf",      HOME / ".config/kitty/kitty.conf"),
    ("swaync.css",      HOME / ".config/swaync/style.css"),
    ("hyprlock.conf",   HOME / ".config/hypr/hyprlock.conf"),
    ("ghostty.ghostty", HOME / ".config/ghostty/config.ghostty"),
    ("htoprc",          HOME / ".config/htop/htoprc"),
]

HEX = re.compile(r"#[0-9A-Fa-f]{6}")
TRIP = re.compile(r"(?<![\d,])(\d{1,3}),(\d{1,3}),(\d{1,3})(?![\d,])")


def active_theme():
    marker = CACHE / "current-theme"
    if marker.exists():
        name = marker.read_text().strip()
        if name:
            return name
    return "golden-hour"


def build_map(theme):
    path = WAL / "themes" / f"{theme}.json"
    if not path.exists():
        sys.exit(f"theme not found: {path}")
    data = json.loads(path.read_text())
    names = [f"color{i}" for i in range(16)] + ["background", "foreground", "cursor"]
    colors, special = data.get("colors", {}), data.get("special", {})
    val2name = {}
    for n in names:
        v = colors.get(n) or special.get(n)
        if v:
            val2name.setdefault(v.lstrip("#").lower(), n)
    return val2name


def hex_repl(m, v2n):
    s = m.group(0)
    if s != s.upper():          # wallust only emits UPPERCASE hex; leave literals
        return s
    n = v2n.get(s[1:].lower())
    return "{{%s}}" % n if n else s


def trip_repl(m, v2n):
    try:
        r, g, b = (int(x) for x in m.groups())
    except ValueError:
        return m.group(0)
    n = v2n.get(f"{r:02x}{g:02x}{b:02x}")
    return "{{%s | rgb}}" % n if n else m.group(0)


def main():
    theme = sys.argv[1] if len(sys.argv) > 1 else active_theme()
    v2n = build_map(theme)
    print(f"→ syncing templates from live configs (theme: {theme})")

    stamp = time.strftime("%Y%m%d-%H%M%S")
    bk = CACHE / "backups" / f"sync-{stamp}"
    (bk / "templates").mkdir(parents=True, exist_ok=True)
    for name, tgt in PAIRS:
        if (TPL / name).exists():
            shutil.copy2(TPL / name, bk / "templates" / name)
        if tgt.exists():
            shutil.copy2(tgt, bk / str(tgt).replace("/", "_"))
    print(f"  ✓ snapshot → {bk}")

    for name, tgt in PAIRS:
        if not tgt.exists():
            print(f"  ! missing config, skipped: {tgt}")
            continue
        src = tgt.read_text()
        out = HEX.sub(lambda m: hex_repl(m, v2n), src)
        out = TRIP.sub(lambda m: trip_repl(m, v2n), out)
        (TPL / name).write_text(out)
        print(f"  {name:16} → {out.count('{{'):3} placeholders")

    # Verify: render and require every config to come back byte-identical.
    subprocess.run(
        ["wallust", "cs", "-f", "pywal", str(WAL / "themes" / f"{theme}.json"), "-q", "-s"],
        capture_output=True,
    )
    bad = []
    for name, tgt in PAIRS:
        snap = bk / str(tgt).replace("/", "_")
        if snap.exists() and tgt.exists() and tgt.read_bytes() != snap.read_bytes():
            bad.append(tgt)
    if bad:
        print("\n✗ MISMATCH — restoring configs (templates were wrong):")
        for t in bad:
            shutil.copy2(bk / str(t).replace("/", "_"), t)
            print(f"  restored {t}")
        sys.exit(1)
    print("\n✓ OK — templates mirror the live configs; theme runs are now safe.")


if __name__ == "__main__":
    main()
