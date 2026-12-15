#!/usr/bin/env bash
# estat-virtualbox.sh — Informe de NOMÉS LECTURA: està al dia VirtualBox i tot el que en depèn?
#
#   ./estat-virtualbox.sh
#
# Comprova:
#   1. VirtualBox instal·lat i si apt en té una versió més nova (repositori d'Oracle).
#   2. Extension Pack: si hi és, que tingui EXACTAMENT la mateixa versió i que sigui utilitzable.
#   3. Guest Additions de cada màquina: si són més antigues que el VirtualBox de l'amfitrió.
# No fa servir sudo i no canvia res. Codi de sortida: 0 si tot és al dia, 1 si hi ha alguna cosa per fer.
set -euo pipefail
IFS=$'\n\t'

ok()    { echo "✔ $*"; }
avis()  { echo "✖ $*"; pendents=$(( pendents + 1 )); }
info()  { echo "• $*"; }
pendents=0

command -v VBoxManage >/dev/null || { echo "✖ No trobo VBoxManage"; exit 1; }

# ---------- 1. VirtualBox ----------
v_full=$(VBoxManage --version)
v="${v_full%%r*}"; v="${v%%_*}"
paquet=$(dpkg-query -W -f '${Package}\n' 'virtualbox-*' 2>/dev/null | grep -E '^virtualbox-[0-9]+\.[0-9]+$' | head -1 || true)
if [[ -n "$paquet" ]]; then
  instal=$(apt-cache policy "$paquet" | sed -n 's/^ *Installed: *//p')
  candidat=$(apt-cache policy "$paquet" | sed -n 's/^ *Candidate: *//p')
  if [[ "$instal" == "$candidat" ]]; then
    ok "VirtualBox $v (paquet $paquet, al dia segons apt)"
  else
    avis "VirtualBox $v: apt té $candidat → apaga les màquines i fes: sudo apt update && sudo apt upgrade"
  fi
  info "apt només sap el que ha baixat l'últim «apt update» (fes-lo si fa dies)."
else
  info "VirtualBox $v (no instal·lat des del repositori d'Oracle: revisa-ho a mà a virtualbox.org)"
fi

# ---------- 2. Extension Pack ----------
ext_v=$(VBoxManage list extpacks | sed -n 's/^Version: *//p' | head -1)
if [[ -z "$ext_v" ]]; then
  ok "Extension Pack: no instal·lat (menys superfície; només cal per a Oracle Cloud o PXE)"
else
  usable=$(VBoxManage list extpacks | sed -n 's/^Usable: *//p' | head -1)
  if [[ "$ext_v" == "$v" && "$usable" == "true" ]]; then
    ok "Extension Pack $ext_v (coincideix i és utilitzable)"
  else
    avis "Extension Pack $ext_v amb VirtualBox $v (Usable: $usable) → ./actualitza-extpack.sh"
  fi
fi

# ---------- 3. Guest Additions de cada màquina ----------
mapfile -t vms < <(VBoxManage list vms | sed -n 's/^"\(.*\)" {.*}$/\1/p')
if (( ${#vms[@]} == 0 )); then
  info "No hi ha màquines registrades."
fi
for vm in "${vms[@]}"; do
  ga=$(VBoxManage guestproperty get "$vm" /VirtualBox/GuestAdd/Version 2>/dev/null | sed -n 's/^Value: *//p')
  estat=$(VBoxManage showvminfo "$vm" --machinereadable 2>/dev/null | sed -n 's/^VMState="\(.*\)"$/\1/p')
  if [[ -z "$ga" ]]; then
    info "$vm ($estat): sense dades de Guest Additions (no instal·lades o mai engegada amb elles)"
  elif [[ "$(printf '%s\n%s\n' "$ga" "$v" | sort -V | head -1)" == "$v" ]]; then
    ok "$vm ($estat): Guest Additions $ga"
  else
    avis "$vm ($estat): Guest Additions $ga, més antigues que $v → mira «Guest Additions» al capítol de manteniment"
  fi
done

echo
if (( pendents == 0 )); then ok "Tot al dia."; else echo "✖ $pendents cosa/es per fer."; exit 1; fi
