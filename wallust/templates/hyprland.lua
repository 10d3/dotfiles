-- ── wallust template for Hyprland ────────────────────────
-- Slot mapping: see templates/waybar.css header
-- Colors used: {{color3 | rgb}} (yellow), {{color0 | rgb}} (crust)
-- Run: wallust theme ~/.config/wallust/themes/golden-hour.json
--       then ~/.config/wallust/apply.sh
-- ──────────────────────────────────────────────────────────

--------------------
---- MONITORS ----
--------------------

hl.monitor({
  output   = "eDP-1",
  mode     = "2560x1440@60.02",
  position = "0x0",
  scale    = "1",
})

-- hl.env("AQ_DRM_DEVICES", "/dev/dri/by-path/pci-0000:06:00.0-card")
hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")

-- Wayland over X11 for better scaling support[reference:2]
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland")


hl.env("XDG_DATA_DIRS",
  "/var/lib/flatpak/exports/share:/home/rley/.local/share/flatpak/exports/share:/usr/local/share:/usr/share")

---------------------
---- MY PROGRAMS ----
---------------------

local mainMod       = "SUPER"
local terminal      = "ghostty"
local fileManager   = "dolphin"
local menu          = "quickshell ipc call launcher toggle"
local themeSwitcher = "~/.config/wallust/rofi-theme.sh"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
  hl.exec_cmd("quickshell")
  hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
  hl.exec_cmd("hyprpaper")
  -- hl.exec_cmd("swaync")
  -- hl.exec_cmd("env DRI_PRIME=0000:06:00.0 __GLX_VENDOR_LIBRARY_NAME=mesa swaync")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("hyprctl setcursor Bibata-Modern-Amber 24")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
  hl.exec_cmd("udiskie &")
  hl.exec_cmd("sh -c 'sleep 1 && xrdb -merge <<< \"Xft.dpi: 120\"'")
  hl.exec_cmd("sh -c 'sleep 1 && gsettings set org.gnome.desktop.interface text-scaling-factor 1.25'")
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
  general = {
    gaps_in     = 5,
    gaps_out    = 5,
    border_size = 1,
    col         = {
      active_border   = { colors = { "rgba({{color3 | rgb}}, 1)", "rgba({{color3 | rgb}}, 1)" }, angle = 45 },
      inactive_border = "rgba({{color0 | rgb}}, 0.67)",
    },
    layout      = "dwindle",
  },
  input = {
    kb_layout    = "us",
    follow_mouse = 1,
    touchpad     = {
      natural_scroll = false,
    },
  },
  dwindle = {
    preserve_split = true,
  },
  decoration = {
    rounding = 12,
    rounding_power = 2,
    dim_inactive = true,
    dim_strength = 0.08
  },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
  },
  xwayland = { force_zero_scaling = true }
})

hl.window_rule({
  name = "no-rounding-fullscreen",
  match = { fullscreen = true },
  rounding = 0,
})

-- Frosted-glass blur for SwayNC notifications + control center (macOS look)
hl.layer_rule({
  name = "swaync-notification-blur",
  match = { namespace = "swaync-notification-window" },
  blur = true,
  ignore_alpha = 0.3,
})

hl.layer_rule({
  name = "swaync-control-center-blur",
  match = { namespace = "swaync-control-center" },
  blur = true,
  ignore_alpha = 0.3,
})

hl.layer_rule({
  name = "quickshell-bar-blur",
  match = { namespace = "quickshell:bar" },
  blur = true,
  ignore_alpha = 0.3,
})

-- 3-finger horizontal swipe switches workspaces (touchpad)
hl.gesture({
  fingers = 3,
  direction = "horizontal",
  action = "workspace",
})

---------------------
---- KEYBINDINGS ----
---------------------

-- Screen Rates
hl.bind(mainMod .. " + F9", hl.dsp.exec_cmd("hyprctl keyword monitor 'eDP-1,2560x1440@165.00500,0x0,1'"))
hl.bind(mainMod .. " + SHIFT + F9", hl.dsp.exec_cmd("hyprctl keyword monitor 'eDP-1,2560x1440@60.02,0x0,1'"))

-- ── Core Binds ─────────────────────────────────────────
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(themeSwitcher))

-- Re-apply the current wallust theme (handy after editing a template)
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("~/.config/wallust/apply.sh"))

-- Wallpaper picker: sets the image AND derives the wallust palette from it
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("~/.config/wallust/wallpaper.sh"))

-- Switch look/profile (palette + style + Hyprland) without changing wallpaper
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("~/.config/wallust/profile-switch.sh"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = 0 }))
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))

-- Dwindle layout helpers
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + G", hl.dsp.layout("togglesplit"))

-- Lock on demand
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"))

-- Special Exit/Shutdown Logic
local exitCmd = "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(exitCmd))

-- ── Navigation (HJKL) ──────────────────────────────────
local directions = { H = "left", L = "right", K = "up", J = "down" }

for key, dir in pairs(directions) do
  -- Focus
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
  -- Move Window
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- ── Resizing ───────────────────────────────────────────
hl.bind(mainMod .. " + ALT + H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })

-- ── Workspaces (1-10) ──────────────────────────────────
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Mouse Scroll Workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- ── Mouse Binds ────────────────────────────────────────
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ── Media & Brightness ─────────────────────────────────
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),
  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
  { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- ── Screenshot ─────────────────────────────────────────
hl.bind("Print", hl.dsp.exec_cmd("grimblast copy area"))
hl.bind("SHIFT" .. " + Print", hl.dsp.exec_cmd("grimblast copy screen"))

-- ── Screenrecording ────────────────────────────────────
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_full_audio.sh"))
hl.bind(mainMod .. " + ALT + M", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_full_mic_only.sh"))
hl.bind(mainMod .. " + ALT + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_full_dual_audio.sh"))
hl.bind(mainMod .. " + ALT + X", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_full_silent.sh"))
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_region_system_audio.sh"))
