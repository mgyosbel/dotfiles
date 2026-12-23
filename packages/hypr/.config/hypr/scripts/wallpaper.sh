#!/bin/bash
# Slideshow wallpaper script using swww
WALLPAPER_DIR="$HOME/dotfiles/wallpapers"
INTERVAL=300

ensure_daemon() {
  if ! swww query >/dev/null 2>&1; then
    pkill -x swww-daemon
    swww-daemon >/dev/null 2>&1 &
    for _ in {1..20}; do
      swww query >/dev/null 2>&1 && return
      sleep 0.5
    done
  fi
}

while true; do
  ensure_daemon
  img=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.webp" \) | shuf -n 1)
  [ -n "$img" ] && swww img --transition-type none "$img"
  sleep "$INTERVAL"
done
