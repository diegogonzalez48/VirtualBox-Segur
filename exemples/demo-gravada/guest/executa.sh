#!/bin/bash
# executa.sh — S'executa DINS la màquina, en un terminal visible (Ptyxis a l'escriptori o tty1 al servidor).
# Espera un número per la cua (FIFO), «tecleja» l'ordre d'aquella línia de ordres.txt i l'executa.
# Quan acaba, deixa el codi de sortida a hecho.N perquè l'amfitrió sàpiga que pot continuar.
# Les ordres són fixes (venen de ordres.txt, que és part del repositori): no s'executa res que arribi de fora.
D=/tmp/demo
cd ~ || exit 1
rm -f "$D"/fet.*
[[ -p "$D/cua" ]] || mkfifo -m 600 "$D/cua"
PROMPT="\e[1;32m$(id -un)@$(hostname)\e[0m:\e[1;34m~\e[0m\$ "
clear
# shellcheck source=/dev/null
printf '\e[1;36m  Demo: VirtualBox + %s\e[0m\n\n' "$(. /etc/os-release && echo "$PRETTY_NAME")"
touch "$D/preparat"
while true; do
  read -r n < "$D/cua" || continue
  [[ "$n" =~ ^[0-9]+$ ]] || continue
  ordre=$(sed -n "${n}p" "$D/ordres.txt")
  [[ -n "$ordre" ]] || continue
  printf '%b' "$PROMPT"
  for ((i = 0; i < ${#ordre}; i++)); do printf '%s' "${ordre:i:1}"; sleep 0.035; done
  sleep 0.5; echo
  bash -c "$ordre"
  echo "$?" > "$D/fet.$n.tmp" && mv "$D/fet.$n.tmp" "$D/fet.$n"
  echo
done
