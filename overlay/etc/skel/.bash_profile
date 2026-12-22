# Auto-iniciar entorno gráfico Profesor OS en tty1
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec startx >/dev/null 2>&1
fi
