#!/usr/bin/env bash
# Power menu (icon tiles, see ~/.config/rofi/tiles.rasi). Everything but lock asks first.

confirm() { ~/bin/confirm.sh "$1?" "$1"; }

row=$(printf "<span size='200%%'>%b</span>\n%s|" \
        '\U000F033E' Lock \
        '\U000F04B2' Suspend \
        '\U000F0343' Logout \
        '\U000F05B3' Windows \
        '\U000F0709' Reboot \
        '\U000F0425' Shutdown |
    rofi -dmenu -no-custom -markup-rows -sep '|' -eh 3 -format i -theme ~/.config/rofi/tiles.rasi \
        -theme-str 'window {width: 28em;} listview {columns: 3; lines: 2;}' \
        -mesg "<b>$(hostname)</b>  <span alpha='60%'>$(uptime -p)</span>") || exit 0

case $row in
    0) ~/bin/lock_screen ;;
    1) confirm Suspend && systemctl suspend ;;
    2) confirm Logout && bspc quit ;;
    3) confirm "Reboot to Windows" && ~/bin/boot-to-windows ;;
    4) confirm Reboot && systemctl reboot ;;
    5) confirm Shutdown && systemctl poweroff ;;
esac
