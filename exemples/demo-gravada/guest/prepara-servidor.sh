#!/bin/sh
# prepara-servidor.sh — S'executa com a root DINS la màquina (edició server).
#  - sudo sense contrasenya NOMÉS durant la demo (l'amfitrió l'esborra en acabar)
#  - substitueix el login de tty1 pel terminal de la demo (executa.sh com a usuari normal)
set -eu
U="${1:?usuari}"
D=/tmp/demo
printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$U" > /etc/sudoers.d/90-demo
chmod 0440 /etc/sudoers.d/90-demo
visudo -cf /etc/sudoers.d/90-demo >/dev/null
systemctl stop demo-terminal.service 2>/dev/null || true
# Que cap login torni a ocupar tty1 durant la demo (--runtime: desapareix en reiniciar).
systemctl mask --runtime getty@tty1.service autovt@tty1.service >/dev/null
systemctl stop getty@tty1.service autovt@tty1.service 2>/dev/null || true
setfont -C /dev/tty1 Lat15-TerminusBold20x10 2>/dev/null || true   # lletra més gran (si hi és)
systemd-run --unit=demo-terminal --collect --uid="$U" --working-directory="/home/$U" \
  -p TTYPath=/dev/tty1 -p StandardInput=tty -p StandardOutput=tty -p StandardError=tty \
  -p TTYReset=yes -p TTYVHangup=yes -E TERM=linux -E HOME="/home/$U" \
  /bin/bash "$D/executa.sh"
chvt 1
