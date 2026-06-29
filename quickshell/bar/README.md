# Quickshell Bar

A minimal Quickshell bar for **Hyprland** ... top of screen.

## Structure

```
~/.config/quickshell/bar/
├── shell.qml            ← entry point (run: quickshell -c ~/.config/quickshell/bar)
├── Bar.qml              ← PanelWindow: layout + layershell config
├── WorkspacesWidget.qml ← dot indicators for workspaces 1-9, clickable
├── WifiWidget.qml       ← wifi icon from signal strength (Quickshell.Networking)
├── BluetoothWidget.qml  ← bluetooth on/off + connected (Quickshell.Bluetooth)
├── VolumeWidget.qml     ← volume icon + %, scroll-wheel to change (Pipewire)
└── BatteryWidget.qml    ← battery icon + %, colour changes at low% (UPower)
```

## Requirements

| Dependency | Purpose |
|---|---|
| `quickshell` | Shell runtime |
| `networkmanager` | WiFi data |
| `bluez` | Bluetooth data |
| `pipewire` + `wireplumber` | Audio/volume |
| `upower` | Battery |
| A **Nerd Font** (e.g. JetBrainsMono NF) | Icons |

## Running

```bash
quickshell -c ~/.config/quickshell/bar
```

Or set as your shell in your Hyprland config:

```ini
# hyprland.conf
exec-once = quickshell -c ~/.config/quickshell/bar
```

## Blur (optional but recommended)

Add these rules to your `hyprland.conf` to get the frosted-glass look:

```ini
layerrule = blur, quickshell:bar
layerrule = ignorezero, quickshell:bar
layerrule = ignorealpha 0.5, quickshell:bar
```

## Fonts

The widgets use two fonts:
- **JetBrainsMono Nerd Font** for the icons (󰤨 󰕾 󰁹 etc.)
- **Inter** for the small percentage numbers

If you use a different Nerd Font, edit the `font.family` lines in each widget.

## Workspace widget

Dot states:

- **Wide capsule** (`──`) = active workspace  
- **Small circle** (●) = occupied (has windows), not focused  
- **Tiny dot** (·) = empty  

Click any dot to jump to that workspace.

## Volume widget

Scroll the mouse wheel over the volume icon to raise/lower volume by 3% per notch.
