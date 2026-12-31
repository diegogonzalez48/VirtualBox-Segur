#!/usr/bin/env bash
# actualitza-extpack.sh — Posa l'Extension Pack a la mateixa versió que VirtualBox, VERIFICAT, o el treu.
#
#   ./actualitza-extpack.sh          baixa l'Extension Pack de la versió instal·lada, en comprova
#                                    el SHA-256 amb el SHA256SUMS oficial i l'instal·la (amb sudo)
#   ./actualitza-extpack.sh --treu   el desinstal·la (amb sudo)
#
# Abans de fer servir sudo, diu què farà i demana confirmació. La llicència (PUEL) s'accepta a mà
# quan VBoxManage la mostra: llegeix-la.
set -euo pipefail
IFS=$'\n\t'

NOM="Oracle VirtualBox Extension Pack"
die() { echo "✖ $*" >&2; exit 1; }
ok()  { echo "✔ $*"; }

command -v VBoxManage >/dev/null || die "No trobo VBoxManage"
command -v curl >/dev/null || die "Falta curl"
v_full=$(VBoxManage --version)
v="${v_full%%r*}"; v="${v%%_*}"
[[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "Versió de VirtualBox no reconeguda: $v_full"
ext_v=$(VBoxManage list extpacks | sed -n 's/^Version: *//p' | head -1)

confirma() { local r; read -r -p "$1 [s/N] " r; [[ "$r" =~ ^[sS]$ ]]; }

if [[ "${1:-}" == "--treu" ]]; then
  [[ -n "$ext_v" ]] || { ok "No hi ha cap Extension Pack instal·lat."; exit 0; }
  confirma "Es desinstal·larà l'Extension Pack $ext_v amb sudo. Continuo?" || die "Cancel·lat."
  sudo VBoxManage extpack uninstall "$NOM"
  ok "Extension Pack desinstal·lat."
  exit 0
fi
[[ -z "${1:-}" ]] || die "Opció desconeguda: $1 (només --treu)"

if [[ "$ext_v" == "$v" ]]; then
  ok "L'Extension Pack ja és la $v. Res a fer."
  exit 0
fi

BASE="https://download.virtualbox.org/virtualbox/${v}"
FITXER="Oracle_VirtualBox_Extension_Pack-${v}.vbox-extpack"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "• Baixant $FITXER i SHA256SUMS de $BASE …"
curl -fsSL --proto '=https' --tlsv1.2 -o "${tmp}/SHA256SUMS" "${BASE}/SHA256SUMS"
curl -fL --proto '=https' --tlsv1.2 -o "${tmp}/${FITXER}" "${BASE}/${FITXER}"
(cd "$tmp" && grep -E "[ *]${FITXER//./\\.}\$" SHA256SUMS | sha256sum -c --status) \
  || die "El SHA-256 de $FITXER no coincideix amb el SHA256SUMS oficial. No l'instal·lo."
ok "SHA-256 correcte."

confirma "S'instal·larà l'Extension Pack $v (abans: ${ext_v:-cap}) amb sudo. Continuo?" || die "Cancel·lat."
sudo VBoxManage extpack install --replace "${tmp}/${FITXER}"

# VBoxSVC recorda la llista antiga fins que passa uns 5 s sense ús: cal esperar SENSE preguntar-li res.
echo "• Comprovant la instal·lació (uns segons)…"
for _ in 1 2 3; do
  sleep 7
  ext_v=$(VBoxManage list extpacks | sed -n 's/^Version: *//p' | head -1)
  if [[ "$ext_v" == "$v" ]]; then break; fi
done
[[ "$ext_v" == "$v" ]] \
  || die "Instal·lat, però VirtualBox encara no el mostra. Tanca VirtualBox i mira: VBoxManage list extpacks"
VBoxManage list extpacks | grep -E '^(Version|Usable):'
ok "Fet."
