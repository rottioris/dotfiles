#!/usr/bin/env bash

readonly END_FILE="/tmp/pomodoro-end"
readonly LABEL_FILE="/tmp/pomodoro-label"
readonly PAUSED_FILE="/tmp/pomodoro-paused"
readonly SESSIONS_FILE="$HOME/.local/share/pomodoro/sessions"

play_sound() {
  if command -v canberra-gtk-play &>/dev/null; then
    canberra-gtk-play --id="complete" 2>/dev/null
  elif [ -f /usr/share/sounds/freedesktop/stereo/complete.oga ]; then
    paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null
  else
    printf "\a" >/dev/tty 2>/dev/null || true
  fi
}

get_sessions() {
  cat "$SESSIONS_FILE" 2>/dev/null || echo 0
}

increment_sessions() {
  mkdir -p "$(dirname "$SESSIONS_FILE")"
  echo $(( $(get_sessions) + 1 )) > "$SESSIONS_FILE"
}

start_timer() {
  local duration=$1 label=$2
  local end=$(( $(date +%s) + duration ))
  echo "$end" > "$END_FILE"
  echo "$label" > "$LABEL_FILE"
  rm -f "$PAUSED_FILE"
}

cancel_timer() {
  rm -f "$END_FILE" "$LABEL_FILE" "$PAUSED_FILE"
}

pause_timer() {
  if [ -f "$PAUSED_FILE" ]; then
    local remaining
    remaining=$(cat "$PAUSED_FILE")
    local end=$(( $(date +%s) + remaining ))
    echo "$end" > "$END_FILE"
    rm -f "$PAUSED_FILE"
  elif [ -f "$END_FILE" ]; then
    local now end remaining
    now=$(date +%s)
    end=$(cat "$END_FILE")
    remaining=$((end - now))
    (( remaining <= 0 )) && return
    echo "$remaining" > "$PAUSED_FILE"
    rm -f "$END_FILE"
  fi
}

auto_cycle() {
  local label
  label=$(cat "$LABEL_FILE" 2>/dev/null)
  case "$label" in
    Focus)
      increment_sessions
      start_timer $((5 * 60)) "Break"
      notify-send "  Pomodoro" "Focus done! Break 5min started"
      ;;
    Break)
      start_timer $((25 * 60)) "Focus"
      notify-send "  Pomodoro" "Break over! Focus 25min started"
      ;;
    Short)
      start_timer $((25 * 60)) "Focus"
      notify-send "  Pomodoro" "Timer done! Focus 25min started"
      ;;
  esac
}

handle_completion() {
  local old_label
  old_label=$(cat "$LABEL_FILE" 2>/dev/null)
  play_sound
  cancel_timer
  auto_cycle
  if [ -z "$old_label" ] || [ "$old_label" = "$(cat "$LABEL_FILE" 2>/dev/null)" ]; then
    notify-send "  Pomodoro" "Timer done!"
  fi
}

# ─── Command handlers ─────────────────────────────────

case "${1:-}" in
  --cancel)
    cancel_timer
    notify-send "  Pomodoro" "Timer cancelled"
    exit
    ;;
  --pause)
    pause_timer
    exit
    ;;
esac

# ─── Display mode ─────────────────────────────────────

if [ ! -f "$END_FILE" ] && [ ! -f "$PAUSED_FILE" ]; then
  echo ""
  exit
fi

if [ -f "$PAUSED_FILE" ]; then
  label=$(cat "$LABEL_FILE" 2>/dev/null || echo "")
  remaining=$(cat "$PAUSED_FILE")
  (( remaining <= 0 )) && { rm -f "$PAUSED_FILE"; handle_completion; echo ""; exit; }
  printf "  %s Paused %02d:%02d [%d]\n" "$label" "$((remaining / 60))" "$((remaining % 60))" "$(get_sessions)"
  exit
fi

end=$(cat "$END_FILE" 2>/dev/null)
[ -z "$end" ] && echo "" && exit

now=$(date +%s)
remaining=$((end - now))

if (( remaining <= 0 )); then
  handle_completion
  echo ""
  exit
fi

label=$(cat "$LABEL_FILE" 2>/dev/null || echo "")
sessions=$(get_sessions)
printf "  %s %02d:%02d [%d]\n" "$label" "$((remaining / 60))" "$((remaining % 60))" "$sessions"
