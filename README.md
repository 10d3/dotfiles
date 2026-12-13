# Dotfiles

My Hyprland rice. Mostly quickshell and wallust, with kitty, rofi, neovim and a
few small scripts around them.

This is a work in progress. I use it every day and the configs run, but a fair
bit is still half-finished and I don't always get the time to tidy it up.

## Preview

<p align="center">
   <img src="look/bar.jpg" alt="bar" width="420" />
   <img src="look/launcher.jpg" alt="app launcher" width="420" />
   <img src="look/notifications.jpg" alt="notification center" width="420" />
   <img src="look/status.jpg" alt="status panel" width="420" />
   <img src="look/picker.jpg" alt="wallpaper picker" width="420" />
</p>

<p align="center">
   <video src="look/1.mp4" controls width="800">Your browser does not support the video tag.</video>
</p>

## Lock screen

A quickshell lockscreen I wrote to replace hyprlock. It draws the wallpaper, then
the same image with its background removed on top, so the clock ends up behind
the subject and the peaks cut through the digits. The background is a blurred
copy, which makes the sharp foreground pop. Auth goes through PAM.

<p align="center">
   <img src="look/lockscreen.jpg" alt="lockscreen" width="720" />
</p>

The cutout is made with `rembg` and cached per wallpaper
(`quickshell/lock-cutout.sh`). Change the wallpaper with the picker and it
regenerates on its own. If you want to work on the look, `lock-test.qml` runs the
surface as an ordinary window so you can't lock yourself out, and `lock.qml` is
the real session lock.

## What's here

- `hypr/` Hyprland config, keybinds, session and screen-record helpers
- `quickshell/` the bar, its drawers, and the lockscreen
- `wallust/` colour theming, palettes pulled from the wallpaper
- `wallpaper-picker/` the wallpaper picker, vendored (see credits)
- `kitty/`, `ghostty/`, `rofi/`, `nvim/`, `neofetch/` terminal and editor bits
- `systemd/` user units for the wallpaper daemon and friends

## Setup

Symlink or copy the folders you want into `~/.config/`. You'll need Hyprland,
quickshell, kitty, rofi, neovim, wallust and awww. Fonts are JetBrainsMono Nerd
Font, icons are Material Symbols Rounded.

## AI tooling

There's an `opencode/` folder with OpenCode config and a few custom skills. It
runs through OpenRouter, with the `superpowers`, `oh-my-openagent` and
`@tarquinen/opencode-dcp` plugins.

## Credits

The wallpaper picker is [qs-wallpaper-picker](https://github.com/magetsu002/qs-wallpaper-picker)
by [Magetsu](https://github.com/magetsu002), MIT. It's vendored under
`wallpaper-picker/` and adapted for this setup (wallust theming, awww backend).
All credit for the picker goes to them.

---

Still to do: more documentation for the `hypr/` config, and an install script to
bootstrap a fresh machine. Issues and PRs are welcome.
