#!/bin/bash
# Slideshow wallpaper script using swww
WALLPAPER_DIR="$HOME/dotfiles/wallpapers"
INTERVAL=300

swww-daemon &
sleep 1

while true; do
  find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.webp" \) |
    shuf -n 1 |
    xargs swww img --transition-type none
  sleep "$INTERVAL"
done
