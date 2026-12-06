#!/usr/bin/env bash
export PACMAN_AUTH=doas

timeout 30 paru -Sy 2>/dev/null

official_list=$(timeout 30 pacman -Qu 2>/dev/null)
aur_list=$(timeout 30 paru -Qum 2>/dev/null)

official_count=$(echo "$official_list" | grep -c .)
aur_count=$(echo "$aur_list" | grep -c .)
total_count=$((official_count + aur_count))

[ "$total_count" -eq 0 ] && notify-send "  Updates" "No hay actualizaciones" && exit

lines="  Update all ($total_count packages)"
[ "$official_count" -gt 0 ] && lines+="\n  Official only ($official_count packages)"
[ "$aur_count" -gt 0 ] && lines+="\n  AUR only ($aur_count packages)"

while IFS= read -r pkg; do
  name=$(echo "$pkg" | awk '{print $1}')
  [ -n "$name" ] && lines+="\n  $name (official)"
done <<< "$official_list"

while IFS= read -r pkg; do
  name=$(echo "$pkg" | awk '{print $1}')
  [ -n "$name" ] && lines+="\n  $name (aur)"
done <<< "$aur_list"

chosen=$(echo -e "$lines" | rofi -dmenu -p "  Updates" -theme ~/.config/rofi/themes/updates.rasi 2>/dev/null)
[ -z "$chosen" ] && exit

run_term() {
  local title="$1" cmd="$2"
  alacritty -t "$title" -e sh -c "
    progress -M 2>/dev/null &
    p=\$!
    $cmd
    kill \$p 2>/dev/null
    rm -f /tmp/polybar-updates*
    echo 0 > /tmp/polybar-updates
    echo 0 > /tmp/polybar-updates-official
    echo 0 > /tmp/polybar-updates-aur
    echo
    read -p 'Presiona Enter...'
  " &
  i3-msg -q "[title=\"$title\"] floating enable, resize set 640 480, move position center"
}

case "$chosen" in
  "  Update all"*)
    run_term "updates" "paru -Syu"
    ;;
  "  Official only"*)
    run_term "updates" "doas pacman -Syu"
    ;;
  "  AUR only"*)
    run_term "updates" "paru -Sua"
    ;;
  "  "*)
    pkg=$(echo "$chosen" | sed 's/^  //; s/ (official)//; s/ (aur)//')
    if echo "$chosen" | grep -q "(official)"; then
      run_term "updates" "doas pacman -S '$pkg'"
    else
      run_term "updates" "paru -S '$pkg'"
    fi
    ;;
esac
