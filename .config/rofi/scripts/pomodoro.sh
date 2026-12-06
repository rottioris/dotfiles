#!/usr/bin/env bash

readonly END_FILE="/tmp/pomodoro-end"
readonly LABEL_FILE="/tmp/pomodoro-label"
readonly PAUSED_FILE="/tmp/pomodoro-paused"
readonly TOTAL_FILE="/tmp/pomodoro-total"

start_timer() {
  local duration=$1 label=$2
  local end=$(( $(date +%s) + duration ))
  echo "$end" > "$END_FILE"
  echo "$label" > "$LABEL_FILE"
  echo "$duration" > "$TOTAL_FILE"
  rm -f "$PAUSED_FILE"
  notify-send "  Pomodoro" "$label: $((duration / 60)) min started"
}

cancel_timer() {
  rm -f "$END_FILE" "$LABEL_FILE" "$PAUSED_FILE" "$TOTAL_FILE"
  notify-send "  Pomodoro" "Timer cancelled"
}

pause_timer() {
  if [ -f "$PAUSED_FILE" ]; then
    local remaining
    remaining=$(cat "$PAUSED_FILE")
    local end=$(( $(date +%s) + remaining ))
    echo "$end" > "$END_FILE"
    rm -f "$PAUSED_FILE"
    notify-send "  Pomodoro" "Timer resumed"
  elif [ -f "$END_FILE" ]; then
    local now end remaining
    now=$(date +%s)
    end=$(cat "$END_FILE")
    remaining=$((end - now))
    (( remaining <= 0 )) && return
    echo "$remaining" > "$PAUSED_FILE"
    rm -f "$END_FILE"
    notify-send "  Pomodoro" "Timer paused"
  fi
}

if [ -f "$END_FILE" ]; then
  options="  Cancel timer"
  options+="\n  Pause timer"
elif [ -f "$PAUSED_FILE" ]; then
  options="  Cancel timer"
  options+="\n  Resume timer"
else
  options="  25 min (focus)"
  options+="\n  5 min (break)"
  options+="\n  15 min (short)"
fi

chosen=$(echo -e "$options" | rofi -dmenu -p "  Pomodoro" -theme ~/.config/rofi/themes/pomodoro.rasi 2>/dev/null)
[ -z "$chosen" ] && exit

case "$chosen" in
  *"25 min"*) start_timer $((25 * 60)) "Focus" ;;
  *"5 min"*)  start_timer $((5 * 60))  "Break" ;;
  *"15 min"*) start_timer $((15 * 60)) "Short" ;;
  *"Cancel"*) cancel_timer ;;
  *"Pause"*)  pause_timer ;;
  *"Resume"*) pause_timer ;;
esac
