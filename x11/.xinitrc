#!/bin/sh

# /etc/X11/xinit/xinitrc
#
# global xinitrc file, used by all X sessions started by xinit (startx)

# invoke global X session script
#

# Arch has no /etc/X11/Xsession; run the distro snippets (dbus env etc.) instead
for f in /etc/X11/xinit/xinitrc.d/?*.sh; do [ -x "$f" ] && . "$f"; done
xset +fp "$HOME/.local/share/fonts"
xset fp rehash
# sxhkd is started by bspwmrc
exec bspwm 2>~/.bspwm.err > ~/.bspwm.out
