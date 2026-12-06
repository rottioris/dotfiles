#!/bin/bash
PIDFILE="/tmp/recording.pid"
ACTIVEFILE="/tmp/recording.active"
OUTDIR="$HOME/Videos"
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
OUTFILE="$OUTDIR/recording-$TIMESTAMP.mp4"

mkdir -p "$OUTDIR"

if [ -f "$ACTIVEFILE" ]; then
    # Stop recording
    sleep 0.1
    if [ -f "$PIDFILE" ]; then
        kill "$(cat "$PIDFILE")" 2>/dev/null
        rm -f "$PIDFILE"
    fi
    rm -f "$ACTIVEFILE"
    notify-send "  Recording stopped" "$OUTFILE"
else
    # Start recording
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
fi
