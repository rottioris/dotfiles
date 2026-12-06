#!/usr/bin/env bash
dir="$HOME/Pictures/screenshots"
mkdir -p "$dir"

OUTDIR="$HOME/Videos"
PIDFILE="/tmp/recording.pid"
ACTIVEFILE="/tmp/recording.active"

if [ -f "$ACTIVEFILE" ]; then
    rec_option="  Stop recording"
else
    rec_option="  Start recording"
fi

options="  Full screen → file"
options+="\n  Active window → file"
options+="\n  Select region → file"
options+="\n  Full screen → clipboard"
options+="\n  Region → clipboard"
options+="\n${rec_option}"

chosen=$(echo -e "$options" | rofi -dmenu -p "󰄀  Capture" -theme ~/.config/rofi/themes/capture.rasi 2>/dev/null)
[ -z "$chosen" ] && exit

file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "$chosen" in
  *"Full screen → file")
    maim "$file" && notify-send "Screenshot" "Saved: $file"
    ;;
  *"Active window → file")
    id=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $5}')
    [ -n "$id" ] && maim -i "$id" "$file" && notify-send "Screenshot" "Saved: $file"
    ;;
  *"Select region → file")
    maim -s "$file" && notify-send "Screenshot" "Saved: $file"
    ;;
  *"Full screen → clipboard")
    maim | xclip -selection clipboard -t image/png && notify-send "Screenshot" "Copied to clipboard"
    ;;
  *"Region → clipboard")
    maim -s | xclip -selection clipboard -t image/png && notify-send "Screenshot" "Copied to clipboard"
    ;;
  *"Start recording"*)
    mkdir -p "$OUTDIR"
    TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
    OUTFILE="$OUTDIR/recording-$TIMESTAMP.mp4"
    ffmpeg -y -nostdin \
           -f x11grab -i :0.0 \
           -f pulse -i default \
           -c:v libx264 -preset ultrafast -crf 18 \
           -c:a aac \
           -movflags +frag_keyframe+empty_moov \
           "$OUTFILE" &
    echo $! > "$PIDFILE"
    touch "$ACTIVEFILE"
    notify-send "  Recording started" "$OUTFILE"
    ;;
  *"Stop recording"*)
    sleep 0.1
    if [ -f "$PIDFILE" ]; then
        kill "$(cat "$PIDFILE")" 2>/dev/null
        rm -f "$PIDFILE"
    fi
    rm -f "$ACTIVEFILE"
    notify-send "  Recording stopped"
    ;;
esac
