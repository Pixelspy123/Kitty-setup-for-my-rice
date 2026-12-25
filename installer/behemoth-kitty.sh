#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
C=${XDG_CONFIG_HOME:-"$HOME/.config"}
S=${XDG_STATE_HOME:-"$HOME/.local/state"}
STATE="$S/behemoth-kitty"
RESTORE="$STATE/restore-point"
MANIFEST="$RESTORE/manifest"

die() { echo "Behemoth Kitty: $*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

usage() {
  cat <<'EOF'
Usage:
  ./install.sh             Apply the Behemoth theme
  ./install.sh uninstall   Restore pre-install configuration
  ./install.sh --help      Show this help
EOF
}

check_os() {
  [ -r /etc/os-release ] || die "Cannot identify this Linux distribution."
  . /etc/os-release
  case " ${ID:-} ${ID_LIKE:-} " in
    *" arch "*|*" cachyos "*) return 0 ;;
    *) die "Arch-based Linux is required." ;;
  esac
}

command_to_package() {
  case "$1" in
    kitty) echo kitty ;;
    fish) echo fish ;;
    bash) echo bash ;;
    fastfetch) echo fastfetch ;;
    kotofetch) echo kotofetch ;;
    starship) echo starship ;;
    oh-my-posh) echo oh-my-posh ;;
    fc-match) echo fontconfig ;;
    *) return 1 ;;
  esac
}

ensure_dependencies() {
  missing=""
  for cmd in kitty fish bash fastfetch kotofetch starship oh-my-posh fc-match; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      pkg=$(command_to_package "$cmd") || continue
      if [ -z "$missing" ]; then missing=$pkg; else missing="$missing $pkg"; fi
    fi
  done

  if ! command -v fc-match >/dev/null 2>&1 ||
     ! fc-match -f '%{family}' "JetBrainsMono Nerd Font" 2>/dev/null | grep -qi 'JetBrainsMono Nerd Font'; then
    case " $missing " in *" ttf-jetbrains-mono-nerd "*) ;; *) missing="$missing ttf-jetbrains-mono-nerd" ;; esac
  fi

  if [ -n "$missing" ]; then
    check_os
    say "Missing packages: $missing"
    say "These will be installed from your enabled pacman repositories."
    if [ ! -t 0 ]; then
      die "Missing dependencies and no interactive terminal for confirmation. Install these packages, then rerun."
    fi
    printf "Install missing packages now? [y/N] "
    IFS= read -r answer
    case "$answer" in y|Y|yes|YES) ;; *) die "Cancelled. No configuration was changed." ;; esac
    command -v sudo >/dev/null 2>&1 || die "sudo is required to install packages."
    # Package names are checked against enabled sync databases before installation.
    available=""
    unavailable=""
    for pkg in $missing; do
      if pacman -Si "$pkg" >/dev/null 2>&1; then
        available="$available $pkg"
      else
        unavailable="$unavailable $pkg"
      fi
    done
    [ -z "$unavailable" ] || die "No enabled pacman package found for:$unavailable. Install these dependencies separately, then rerun."
    # shellcheck disable=SC2086
    sudo pacman -S --needed $available
  fi
}

backup_once() {
  if [ -f "$MANIFEST" ]; then
    say "Original restore point already exists; keeping it."
    return
  fi

  mkdir -p "$RESTORE/files"
  : > "$MANIFEST"
  # These are the only paths managed by this installer.
  for path in \
    "$C/kitty/kitty.conf" \
    "$C/kitty/themes/serpantinum.conf" \
    "$C/kitty/themes/behemoth.conf" \
    "$C/fish/conf.d/behemoth-kitty.fish" \
    "$C/fastfetch/config.jsonc" \
    "$C/fastfetch/config-bash.jsonc" \
    "$C/starship.toml" \
    "$C/oh-my-posh/tokyo.omp.json" \
    "$C/behemoth-kitty/current-theme" \
    "$HOME/.bashrc" \
    "$HOME/.bash_profile"
  do
    if [ -e "$path" ]; then
      rel=$(printf '%s' "$path" | sed 's#^/##; s#/#__#g')
      dest="$RESTORE/files/$rel"
      cp -a "$path" "$dest"
      printf 'Y|%s|%s\n' "$path" "$dest" >> "$MANIFEST"
    else
      printf 'N|%s|\n' "$path" >> "$MANIFEST"
    fi
  done
  say "Created original restore point: $RESTORE"
}

apply_theme() {
  [ -d "$ROOT/themes/behemoth" ] || die "Theme assets are missing."
  ensure_dependencies
  backup_once

  T="$ROOT/themes/behemoth"
  mkdir -p "$C/kitty/themes" "$C/fish/conf.d" "$C/fastfetch" \
    "$C/oh-my-posh" "$C/behemoth-kitty"

  install -m 644 "$T/kitty.conf" "$C/kitty/kitty.conf"
  # Serpantinum owns the terminal foreground/background. Preserve an existing
  # shell-managed file; ship the known original palette only as a first-install default.
  if [ ! -e "$C/kitty/themes/serpantinum.conf" ]; then
    install -m 644 "$T/serpantinum.conf" "$C/kitty/themes/serpantinum.conf"
  fi
  install -m 644 "$T/kitty-theme.conf" "$C/kitty/themes/behemoth.conf"
  install -m 644 "$T/fish-colors.fish" "$C/fish/conf.d/behemoth-kitty.fish"
  install -m 644 "$T/fastfetch-fish.jsonc" "$C/fastfetch/config.jsonc"
  install -m 644 "$T/fastfetch-bash.jsonc" "$C/fastfetch/config-bash.jsonc"
  install -m 644 "$T/starship.toml" "$C/starship.toml"
  install -m 644 "$T/oh-my-posh.omp.json" "$C/oh-my-posh/tokyo.omp.json"

  if [ ! -f "$HOME/.bashrc" ]; then
    : > "$HOME/.bashrc"
  fi
  # Rebuild the managed block without touching other Bash customizations.
  bashrc_mode=$(stat -c '%a' "$HOME/.bashrc")
  bashrc_tmp=$(mktemp "$HOME/.bashrc.XXXXXX")
  trap 'rm -f "$bashrc_tmp"' EXIT HUP INT TERM
  awk '
    /^# >>> Behemoth Kitty >>>$/ { inside=1; next }
    /^# <<< Behemoth Kitty <<</ { inside=0; next }
    !inside { print }
  ' "$HOME/.bashrc" > "$bashrc_tmp"

  bashrc_has_starship=0
  bashrc_has_fastfetch=0

  if grep -Ev '^[[:space:]]*#' "$bashrc_tmp" |
     grep -Eq 'starship[[:space:]]+init[[:space:]]+bash'; then
    bashrc_has_starship=1
  fi

  if grep -Ev '^[[:space:]]*#' "$bashrc_tmp" |
     grep -Eq '(^|[;&|[:space:]])fastfetch([[:space:]]|$)'; then
    bashrc_has_fastfetch=1
  fi

  cat "$bashrc_tmp" > "$HOME/.bashrc"
  chmod "$bashrc_mode" "$HOME/.bashrc"
  rm -f "$bashrc_tmp"
  trap - EXIT HUP INT TERM

  {
    printf '\n%s\n' '# >>> Behemoth Kitty >>>'
    printf '%s\n' 'if [[ $- == *i* ]]; then'

    if [ "$bashrc_has_starship" -eq 0 ]; then
      cat <<'EOF'
    if command -v starship >/dev/null 2>&1; then
        eval "$(starship init bash)"
    fi
EOF
    fi

    if [ "$bashrc_has_fastfetch" -eq 0 ]; then
      cat <<'EOF'
    if command -v fastfetch >/dev/null 2>&1; then
        fastfetch --config "${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/config-bash.jsonc"
    fi
EOF
    fi

    printf '%s\n' 'fi' '# <<< Behemoth Kitty <<<'
  } >> "$HOME/.bashrc"

  if [ ! -f "$HOME/.bash_profile" ]; then
    printf '%s\n' '[[ -f ~/.bashrc ]] && . ~/.bashrc' > "$HOME/.bash_profile"
  fi

  printf '%s\n' behemoth > "$C/behemoth-kitty/current-theme"
  say "Behemoth Kitty theme installed."
  say "Original configuration backup: $RESTORE"
}

restore_originals() {
  [ -f "$MANIFEST" ] || die "No Behemoth Kitty restore point was found. Nothing to restore."
  while IFS='|' read -r existed path backup; do
    [ -n "$path" ] || continue
    if [ "$existed" = Y ]; then
      [ -e "$backup" ] || die "Backup file is missing: $backup"
      mkdir -p "$(dirname "$path")"
      cp -a "$backup" "$path"
      say "Restored: $path"
    else
      rm -f "$path"
      say "Removed installer-created file: $path"
    fi
  done < "$MANIFEST"

  # Remove only empty directories created by the installer.
  for dir in "$C/kitty/themes" "$C/kitty" "$C/fish/conf.d" "$C/fish" \
    "$C/fastfetch" "$C/oh-my-posh" "$C/behemoth-kitty"; do
    rmdir "$dir" 2>/dev/null || :
  done
  say "Uninstalled. Original files restored; backup retained at $RESTORE"
}

case "${1:-install}" in
  install|"") apply_theme ;;
  uninstall) restore_originals ;;
  --help|-h) usage ;;
  *) usage; exit 2 ;;
esac
