#!/usr/bin/env bash
export PACMAN_AUTH=doas

cache_total="/tmp/polybar-updates"
cache_official="/tmp/polybar-updates-official"
cache_aur="/tmp/polybar-updates-aur"
now=$(date +%s)

refresh=0
if [ ! -f "$cache_total" ] || [ "$((now - $(stat -c %Y "$cache_total" 2>/dev/null || echo 0)))" -ge 3600 ]; then
  refresh=1
fi

if [ "$refresh" -eq 1 ]; then
  timeout 30 paru -Sy >/dev/null 2>&1
  timeout 30 pacman -Qu 2>/dev/null | grep -c . > "$cache_official" 2>/dev/null || echo 0 > "$cache_official"
  timeout 30 paru -Qum 2>/dev/null | grep -c . > "$cache_aur" 2>/dev/null || echo 0 > "$cache_aur"
  total=$(($(cat "$cache_official") + $(cat "$cache_aur")))
  echo "$total" > "$cache_total"
fi

total=$(cat "$cache_total" 2>/dev/null || echo 0)
if [ "$total" -gt 0 ]; then
  echo " $total"
else
  echo "○"
fi
