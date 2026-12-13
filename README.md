# Dotfiles



A minimal, styled dotfiles collection for Hyprland, Kitty, Rofi, Neovim, and related tools.

**Status:** Work in progress — I just began this collection and haven't finished it yet, and I don't have time to complete it right now.

**Preview**

<p align="center">
   <img src="look/1.jpg" alt="rice-1" width="320" />
   <img src="look/2.jpg" alt="rice-2" width="320" />
   <img src="look/3.jpg" alt="rice-3" width="320" />
 <img src="look/4.jpg" alt="rice-4" width="320" />
 <img src="look/5.jpg" alt="rice-5" width="320" />
 <img src="look/6.jpg" alt="rice-6" width="320" />
 <img src="look/7.jpg" alt="rice-7" width="320" />
 <img src="look/8.jpg" alt="rice-8" width="320" />
 <img src="look/9.jpg" alt="rice-9" width="640" />

</p>

<p align="center">
   <video src="look/1.mp4" controls width="800">Your browser does not support the video tag.</video>
</p>

**About this ricing**

- **What this is:** A personal ricing/dotfiles collection focused on aesthetics and usability for Hyprland, the Kitty terminal, Rofi launcher, and Neovim.
- **Quick note:** This repo is early-stage — configs are usable but not fully polished.

**Lock screen**

A custom quickshell lockscreen that replaces hyprlock. The wallpaper is drawn, then the
same image with its background removed on top — so the clock sits *behind* the subject and
the peaks cut through the digits. The background is a blurred copy, so the sharp foreground
pops. Password auth goes through PAM.

<p align="center">
   <img src="look/lockscreen.jpg" alt="lockscreen" width="720" />
</p>

- The cutout is generated with `rembg` and cached per wallpaper (`quickshell/lock-cutout.sh`).
- It follows your wallpaper — changing it (via the picker) regenerates the cutout in the background.
- `lock-test.qml` runs the surface as a plain window for safe iteration; `lock.qml` is the real session lock.

**What you'll find**

- **hypr/** — Hyprland compositor configs, wallpaper settings, lockscreen image, and useful helper scripts for screen recording and session controls.
- **kitty/** — `kitty.conf` plus adaptive theme variants (dark, light, no-preference).
- **rofi/** — Rofi theme and launcher customizations.
- **nvim/** — A LazyVim-based Neovim setup with local plugin and keymap tweaks in `lua/config/`.
- **opencode/** — OpenCode/OpenAgent configs for AI tooling and custom skills.
- quickshell/ - Quickshell bar widget plus a custom depth-effect lockscreen (`lock.qml`)
- wallpaper-picker/ - Quickshell wallpaper picker (local + Wallhaven search; vendored — see Credits)
- wallust/ - wallust-based colour theming (palettes derived from the wallpaper)

**Usage (quick start)**

1. Copy or symlink folders to your config locations (example):

    - `~/.config/hypr/` — for Hyprland
    - `~/.config/kitty/` — for Kitty
    - `~/.config/rofi/` — for Rofi
    - `~/.config/nvim/` — for Neovim

2. Install required tools: Hyprland, Kitty, Rofi, Neovim, plus any helpers referenced in the `hypr/scripts/` folder.

3. Tweak fonts, icon themes, and the wallpaper path to match your system.

**Opencode / AI tooling**

This repository includes an `opencode/` folder with OpenCode/OpenAgent configuration and custom skills. The setup uses **OpenRouter** as the provider.

**Plugins:**
- `superpowers` — Enhanced capabilities for workflow automation
- `oh-my-openagent` — OpenAgent extensions and agent configurations
- `@tarquinen/opencode-dcp` — Dynamic Context Pruning for optimized context handling

Custom skills and agent definitions are available in the `opencode/` folder.

**Files of interest**

- [hypr/hyprland.conf](hypr/hyprland.conf) — main Hyprland settings
- [kitty/kitty.conf](kitty/kitty.conf) — terminal setup and theme includes
- [rofi/config.rasi](rofi/config.rasi) — Rofi theme
- [nvim/init.lua](nvim/init.lua) — Neovim bootstrap
- [opencode/opencode.json](opencode/opencode.json) — OpenCode config
- [look/1.jpg](look/1.jpg), [look/2.jpg](look/2.jpg), [look/3.jpg](look/3.jpg), [look/1.mp4](look/1.mp4)

**Next steps & how you can help**

- Polish Hyprland section and document key options in `hypr/hyprland.conf`.
- Add installation scripts or a setup checklist for new machines.
- If you have feedback or want to contribute aesthetics or fixes, open an issue or PR.

**Credits**

- **Wallpaper picker** — [`qs-wallpaper-picker`](https://github.com/magetsu002/qs-wallpaper-picker)
  by **[Magetsu](https://github.com/magetsu002)** (MIT). Vendored under `wallpaper-picker/` and
  adapted for this rice (wallust theming + awww backend); all credit for the picker goes to the
  original author.

---

If you'd like, I can:

- expand the `hypr/` documentation with annotated snippets,
- add a small install script to bootstrap configs,
- or create a dedicated gallery page for more photos/videos.
