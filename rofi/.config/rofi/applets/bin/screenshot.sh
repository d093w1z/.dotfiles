#!/usr/bin/env bash
# Screenshot menu (icon tiles, see ~/.config/rofi/tiles.rasi): saves to
# ~/Pictures/Screenshots, copies to the clipboard and opens the result in viewnior.

dir="$(xdg-user-dir PICTURES)/Screenshots"
file="$dir/Screenshot_$(date +%Y-%m-%d-%H-%M-%S).png"
mkdir -p "$dir"

notify() { dunstify -u low -r 699 "$@"; }

shot() {  # shot [maim options]
    sleep 0.5   # let rofi disappear
    maim -u -f png "$@" "$file" || { rm -f "$file"; exit 1; }   # e.g. selection cancelled
    xclip -selection clipboard -t image/png < "$file"
    notify "Copied to clipboard."
    viewnior "$file"
    if [[ -e $file ]]; then notify "Screenshot saved."; else notify "Screenshot deleted."; fi
}

countdown() {
    for ((s = $1; s > 0; s--)); do
        notify -t 1000 "Taking shot in: $s"
        sleep 1
    done
    dunstify -C 699   # keep the countdown out of the picture
}

row=$(printf "<span size='200%%'>%b</span>\n%s|" \
        '\U000F0379' Screen \
        '\U000F019E' Area \
        '\U000F05AF' Window \
        '\U000F051B' 'In 5s' \
        '\U000F051B' 'In 10s' |
    rofi -dmenu -no-custom -markup-rows -sep '|' -eh 3 -format i -theme ~/.config/rofi/tiles.rasi \
        -theme-str 'window {width: 38em;} listview {columns: 5; lines: 1;}' \
        -mesg "<b>Screenshot</b>  <span alpha='60%'>${dir/#$HOME/\~}</span>") || exit 0

case $row in
    0) shot ;;
    1) shot -s -b 2 -c 0.35,0.55,0.85,0.25 -l ;;
    2) shot -i "$(xdotool getactivewindow)" ;;
    3) countdown 5; shot ;;
    4) countdown 10; shot ;;
esac
