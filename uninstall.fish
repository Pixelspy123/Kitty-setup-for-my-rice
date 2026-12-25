#!/usr/bin/env fish
set -l d (dirname (status --current-filename))
sh "$d/installer/behemoth-kitty.sh" uninstall
