#!/bin/sh
export LANG=es_MX.UTF-8
export LC_ALL=es_MX.UTF-8
export LANGUAGE=es_MX:es_419:es
export XDG_CURRENT_DESKTOP=Openbox

# Teclado español Latinoamérica
setxkbmap latam 2>/dev/null || setxkbmap es 2>/dev/null || true

# Activar cursor visible
xsetroot -cursor_name left_ptr

exec dbus-run-session openbox-session
