#!/usr/bin/env bash

# Pre-crear caché de updates para que polybar no corra paru -Sy al inicio
echo 0 > /tmp/polybar-updates
echo 0 > /tmp/polybar-updates-official
echo 0 > /tmp/polybar-updates-aur

# Terminar las instancias de barra que ya se estén ejecutando
killall -q polybar

# Esperar a que los procesos hayan sido destruidos por completo
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done

# Lanzar la barra principal
polybar main &
