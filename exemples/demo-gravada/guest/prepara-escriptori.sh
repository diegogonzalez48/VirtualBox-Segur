#!/bin/sh
# prepara-escriptori.sh — S'executa com a root DINS la màquina (edició desktop).
#  - sudo sense contrasenya NOMÉS durant la demo (l'amfitrió l'esborra en acabar)
#  - inici de sessió automàtic a GDM i sense l'assistent de benvinguda
set -eu
U="${1:?usuari}"
D=/tmp/demo
printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$U" > /etc/sudoers.d/90-demo
chmod 0440 /etc/sudoers.d/90-demo
visudo -cf /etc/sudoers.d/90-demo >/dev/null
sed "s/@USUARI@/$U/" "$D/custom.conf" > /etc/gdm3/custom.conf
chmod 0644 /etc/gdm3/custom.conf
install -d -o "$U" -g "$U" "/home/$U/.config"
echo yes > "/home/$U/.config/gnome-initial-setup-done"
chown "$U:$U" "/home/$U/.config/gnome-initial-setup-done"
# Reinicia el gestor de sessions només si encara no hi ha sessió de l'usuari (així es pot repetir).
if ! pgrep -u "$U" -x gnome-shell >/dev/null; then
  systemctl restart display-manager
fi
