# Behemoth Kitty

A coordinated Kitty + Fish + Bash theme for Arch-based Linux.

## One-command install

After this repository is published to `Pixelspy123/Kitty-setup-for-my-rice`, run:

```fish
curl -fsSL https://raw.githubusercontent.com/Pixelspy123/Kitty-setup-for-my-rice/main/install.fish | fish
```

The bootstrap downloads the repository archive, runs the installer, and cleans up its temporary files. It does not require cloning the repository first.

For a local checkout:

```sh
./install.sh
```

The installer checks for required commands and offers to install missing packages from enabled pacman repositories. It does not run an AUR helper or execute third-party build scripts.

## What it configures

- Kitty configuration with a Serpantinum base palette (`#ffffff` foreground / `#1a1a1a` background) and Behemoth pastel ANSI accents
- Fish colors, Fastfetch, KotoFetch, and Oh My Posh
- Bash Starship prompt and Fastfetch
- Timestamped backup/restore point before first installation

## Backup and uninstall

The original pre-install files are retained at:

`~/.local/state/behemoth-kitty/restore-point/`

Re-running the installer updates the theme without replacing that original restore point. Uninstall restores the original files and removes files created by the installer. Backups are retained after uninstall.

## Notes

The Kitty palette is reconstructed from the supplied Fish/Fastfetch colors because the original Kitty theme files were not present in the audit. The font is JetBrainsMono Nerd Font. An existing `~/.config/kitty/themes/serpantinum.conf` is preserved and used as the base; the bundled Serpantinum file is installed only when that file does not already exist. Behemoth's accent overlay does not set `foreground` or `background`.

## Screenshots

### Desktop overview

![Desktop overview with Kitty, Fastfetch, and the Behemoth desktop](screenshots/desktop-overview.webp)

### Behemoth Kitty desktop

![Behemoth Kitty desktop with the updated terminal setup](screenshots/behemoth-kitty-desktop.webp)

### Fish shell

![Fastfetch running in Fish with the Behemoth Kitty theme](screenshots/fastfetch-fish.webp)

### Bash shell

![Fastfetch running in Bash with the alternate ASCII-art layout](screenshots/fastfetch-bash.webp)

## Full screen recording

Watch the complete 3-minute-29-second Behemoth Kitty demonstration:

[![Watch the Behemoth Kitty full desktop demonstration](https://img.youtube.com/vi/aLLJcRq9cCM/maxresdefault.jpg)](https://youtu.be/aLLJcRq9cCM)

**[▶ Watch on YouTube](https://youtu.be/aLLJcRq9cCM)**

Prefer downloading the original video?

[Download the full Behemoth Kitty demo (MP4)](https://github.com/Pixelspy123/Kitty-setup-for-my-rice/releases/tag/v1.1.1)
