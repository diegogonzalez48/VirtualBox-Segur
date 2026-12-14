#!/bin/sh
# sessio.sh — S'executa com a l'usuari de la demo DINS la màquina (edició desktop).
# Ajusta l'escriptori perquè res tapi la gravació i obre el terminal de la demo maximitzat.
XDG_RUNTIME_DIR="/run/user/$(id -u)"
DBUS_SESSION_BUS_ADDRESS="unix:path=${XDG_RUNTIME_DIR}/bus"
export XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS
gsettings set org.gnome.desktop.session idle-delay 0 || true
gsettings set org.gnome.desktop.screensaver lock-enabled false || true
gsettings set org.gnome.desktop.notifications show-banners false || true
gsettings set org.gnome.Ptyxis use-system-font false 2>/dev/null || true
gsettings set org.gnome.Ptyxis font-name "Monospace 15" 2>/dev/null || true
systemctl --user stop demo-terminal.service 2>/dev/null || true
if command -v ptyxis >/dev/null; then
  exec systemd-run --user --collect --unit=demo-terminal ptyxis --new-window --maximize -- bash /tmp/demo/executa.sh
else
  exec systemd-run --user --collect --unit=demo-terminal gnome-terminal --maximize -- bash /tmp/demo/executa.sh
fi
