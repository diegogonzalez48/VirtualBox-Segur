#!/usr/bin/env bash
# demo-vbox.sh — Demo gravada i subtitulada de VirtualBox amb Ubuntu (server o desktop).
#
# Crea una màquina amb VBoxManage, hi instal·la Ubuntu de manera desatesa amb les Guest Additions,
# obre un terminal visible dins la màquina, hi «tecleja» i executa les ordres de ordres-<edició>.txt,
# ho grava tot amb la gravació de VirtualBox i munta un vídeo amb subtítols.
#
# Ús:  ./demo-vbox.sh [MODE] [OPCIONS]
#   (sense mode)   grava la demo completa (crea la màquina; ~30-75 min)
#   --comprova     només comprova els requisits de l'amfitrió; no canvia res
#   --assaig       executa les ordres en una màquina JA instal·lada, sense muntar vídeo
#   --continua     continua una gravació aturada (la màquina ha de seguir encesa)
#   --munta        torna a muntar el vídeo amb la gravació que ja hi ha
#   --esborra      esborra la màquina de la demo (demana confirmació)
# Opcions:
#   --edicio server|desktop   (per defecte: desktop)
#   --ubuntu 26.04            versió d'Ubuntu (per defecte: 26.04)
#   --nom NOM                 nom de la màquina (per defecte: demo-server / demo-escriptori)
#   --clau FITXER             fitxer amb la contrasenya de la màquina (per defecte: $DEMO_DIR/clau-NOM)
#   --locale es_ES            idioma de la instal·lació (per defecte: es_ES)
#   --headless                sense obrir la finestra (només amb --assaig: gravant, el vídeo surt negre)
# Variables:  DEMO_DIR (per defecte: ~/demo-vbox)
#
# No fa servir sudo a l'amfitrió i no toca cap altra màquina virtual.
set -euo pipefail
IFS=$'\n\t'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${DEMO_DIR:-${HOME}/demo-vbox}"
GA_ISO="/usr/share/virtualbox/VBoxGuestAdditions.iso"
GUSER="demo"           # usuari dins la màquina
GD="/tmp/demo"         # carpeta de treball dins la màquina
RES_W=1280; RES_H=800

die()  { echo "✖ $*" >&2; exit 1; }
info() { echo "• $*"; }
ok()   { echo "✔ $*"; }

# ---------- arguments ----------
MODE="grava"; EDICIO="desktop"; UBU_VER="26.04"; VM=""; PWF=""; LOCALE="es_ES"; START_MODE="gui"
while (( $# )); do
  case "$1" in
    --comprova|--assaig|--continua|--munta|--esborra) MODE="${1#--}" ;;
    --edicio)   EDICIO="${2:?falta el valor de --edicio}"; shift ;;
    --ubuntu)   UBU_VER="${2:?falta el valor de --ubuntu}"; shift ;;
    --nom)      VM="${2:?falta el valor de --nom}"; shift ;;
    --clau)     PWF="${2:?falta el valor de --clau}"; shift ;;
    --locale)   LOCALE="${2:?falta el valor de --locale}"; shift ;;
    --headless) START_MODE="headless" ;;
    -h|--help)  sed -n '2,25p' "$0"; exit 0 ;;
    *) die "Opció desconeguda: $1 (mira --help)" ;;
  esac
  shift
done
if [[ "$START_MODE" == "headless" && "$MODE" == "grava" ]]; then
  die "Amb --headless la gravació surt negra (VirtualBox 7.2 + VMSVGA només grava si hi ha finestra). Grava sense --headless; fes-lo servir només amb --assaig."
fi
[[ "$EDICIO" == "server" || "$EDICIO" == "desktop" ]] || die "--edicio ha de ser server o desktop"
[[ "$UBU_VER" =~ ^[0-9]{2}\.[0-9]{2}$ ]] || die "Versió d'Ubuntu no vàlida: $UBU_VER"
[[ "$LOCALE" =~ ^[a-z]{2}_[A-Z]{2}$ ]] || die "Locale no vàlid: $LOCALE"
if [[ -z "$VM" ]]; then
  if [[ "$EDICIO" == "server" ]]; then VM="demo-server"; else VM="demo-escriptori"; fi
fi
[[ "$VM" =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,40}$ ]] || die "Nom de màquina no vàlid: $VM"
PWF="${PWF:-${WORK}/clau-${VM}}"
OUT="${WORK}/sortida-${VM}"
TSV="${OUT}/passos.tsv"
ISO_DIR="${WORK}/iso"
VMS_DIR="${WORK}/vms"
ORDRES="${DIR}/ordres-${EDICIO}.txt"
UBU_URL="https://releases.ubuntu.com/${UBU_VER}"
[[ "$EDICIO" == "server" ]] && ISO_TIPUS="live-server" || ISO_TIPUS="desktop"

# Línies útils de ordres-<edició>.txt (sense comentaris ni línies buides)
mapfile -t PASSOS < <(grep -vE '^[[:space:]]*(#|$)' "$ORDRES")
(( ${#PASSOS[@]} > 0 )) || die "No hi ha cap ordre a $ORDRES"
for p in "${PASSOS[@]}"; do
  [[ "$p" =~ ^[0-9]+\|[^|]+\|.+$ ]] || die "Línia mal formada a $ORDRES: $p"
  ordre_p="${p#*|}"; ordre_p="${ordre_p#*|}"
  [[ "$ordre_p" != *"'"* ]] || die "Les ordres no poden tenir cometes simples: $ordre_p"
done

# ---------- funcions ----------
T0=""
pas() {  # pas <velocitat> <text>  → línia de subtítol (si s'està gravant)
  local vel="$1"; shift
  echo "▶ $*"
  [[ -n "$T0" ]] && printf '%s\t%s\t%s\n' "$(( $(date +%s) - T0 ))" "$vel" "$*" >> "$TSV"
  return 0
}
estat() { VBoxManage showvminfo "$VM" --machinereadable 2>/dev/null | grep -E '^VMState=' | cut -d'"' -f2 || true; }
gexec() {  # ordre dins la màquina com a usuari de la demo
  # A VirtualBox 7.2, el que va després de -- són NOMÉS els arguments (sense argv0).
  VBoxManage guestcontrol "$VM" run --username="$GUSER" --passwordfile="$PWF" \
    --exe=/bin/sh --wait-stdout --wait-stderr -- -c "$1"
}
groot() {  # ordre dins la màquina com a root (sense cometes simples a dins)
  gexec "sudo -S -p '' sh -c '$1' < ${GD}/clau"
}
espera_guestcontrol() {
  local limit=$(( $(date +%s) + 1800 )) n=0 err
  until err=$(gexec "true" 2>&1 >/dev/null); do
    n=$(( n + 1 ))
    (( n % 12 == 0 )) && info "Esperant guestcontrol… últim error: ${err##*error: }"
    (( $(date +%s) < limit )) || die "No puc executar ordres dins la màquina. Últim error: $err"
    sleep 10
  done
  gexec "cloud-init status --wait > /dev/null 2>&1; true" || true
}

te_ordre()     { command -v "$1" >/dev/null; }
vbox_respon()  { timeout 30 VBoxManage list vms >/dev/null 2>&1; }  # VBoxSVC viu i sense bloquejos
kvm_carregat() { grep -qE '^kvm_(intel|amd) ' /proc/modules; }
vbox_72()      { [[ "$(printf '%s\n7.2.0\n' "$1" | sort -V | head -1)" == "7.2.0" ]]; }
te_filtre()    { ffmpeg -hide_banner -filters 2>/dev/null | grep ' subtitles ' >/dev/null; }  # sense -q: evita SIGPIPE amb pipefail
te_x264()      { ffmpeg -hide_banner -encoders 2>/dev/null | grep libx264 >/dev/null; }
te_dejavu()    { fc-match "DejaVu Sans Mono" | grep -i dejavu >/dev/null; }
arriba_ubuntu(){ curl -fsI --proto '=https' --tlsv1.2 -o /dev/null "${UBU_URL}/SHA256SUMS"; }

comprova() {  # escriu ✔/✖ per a cada requisit; retorna el nombre de problemes
  local errors=0 v ext lliure cal=35
  revisa() {  # revisa <missatge si va bé> <missatge si falla> <ordre…>
    if "${@:3}"; then ok "$1"; else echo "✖ $2"; errors=$(( errors + 1 )); fi
  }
  for c in VBoxManage ffmpeg python3 curl sha256sum fc-match; do revisa "$c" "Falta $c" te_ordre "$c"; done
  if te_ordre VBoxManage; then
    v=$(VBoxManage --version | cut -d r -f1)
    revisa "VirtualBox $v" "Cal VirtualBox 7.2 o posterior (tens $v)" vbox_72 "$v"
    revisa "El servei de VirtualBox (VBoxSVC) respon" \
      "VirtualBox no respon: tanca'l del tot i torna-ho a provar (annex de problemes)" vbox_respon
    ext=$(VBoxManage list extpacks | sed -n 's/^Version: *//p' | head -1)
    if [[ -n "$ext" && "$ext" != "$v" ]]; then
      echo "✖ L'Extension Pack és $ext i VirtualBox $v: actualitza'l o desinstal·la'l"; errors=$(( errors + 1 ))
    fi
  fi
  revisa "ISO de les Guest Additions" "No trobo $GA_ISO" test -f "$GA_ISO"
  if te_ordre ffmpeg; then
    revisa "ffmpeg amb libass" "ffmpeg sense el filtre subtitles (libass)" te_filtre
    revisa "ffmpeg amb libx264" "ffmpeg sense libx264" te_x264
  fi
  te_ordre fc-match && revisa "Lletra DejaVu" "Falta la lletra DejaVu (paquet fonts-dejavu-core)" te_dejavu
  revisa "Accés a ${UBU_URL}" "No arribo a ${UBU_URL}" arriba_ubuntu
  mkdir -p "$WORK"
  lliure=$(df -BG --output=avail "$WORK" | tail -1 | tr -dc '0-9')
  [[ "$EDICIO" == "desktop" ]] && cal=55
  revisa "Espai lliure: ${lliure} GB" "Calen ${cal} GB lliures a $WORK (n'hi ha ${lliure})" test "$lliure" -ge "$cal"
  if kvm_carregat; then
    echo "• KVM està carregat. Si la màquina no arrenca o la finestra es penja: sudo modprobe -r kvm_intel kvm (o kvm_amd)"
  fi
  if VBoxManage showvminfo "$VM" >/dev/null 2>&1; then
    echo "• Ja existeix la màquina $VM (per gravar de nou: $0 --esborra --edicio $EDICIO)"
  fi
  return "$errors"
}

copia_al_convidat() {  # copia els fitxers de guest/ i la llista d'ordres
  local tmp; tmp=$(mktemp -d)
  printf '%s\n' "${PASSOS[@]}" | cut -d'|' -f3- > "${tmp}/ordres.txt"
  cp "${DIR}"/guest/{executa.sh,prepara-escriptori.sh,prepara-servidor.sh,sessio.sh,custom.conf} "$tmp/"
  cp "$PWF" "${tmp}/clau"
  chmod 600 "$tmp"/*
  gexec "rm -rf ${GD} && mkdir -p ${GD} && chmod 700 ${GD}"
  VBoxManage guestcontrol "$VM" copyto --username="$GUSER" --passwordfile="$PWF" \
    --target-directory="${GD}/" "$tmp"/*
  rm -rf "$tmp"
  gexec "chmod 600 ${GD}/*"
}

obre_terminal() {  # deixa el terminal de la demo obert i esperant ordres
  if [[ "$EDICIO" == "desktop" ]]; then
    groot "sh ${GD}/prepara-escriptori.sh ${GUSER}" || die "Ha fallat la preparació de l'escriptori."
    local limit=$(( $(date +%s) + 300 ))
    until gexec "pgrep -u ${GUSER} -x gnome-shell > /dev/null"; do
      (( $(date +%s) < limit )) || die "La sessió d'escriptori no arrenca (gnome-shell)."
      sleep 5
    done
    sleep 15
    VBoxManage controlvm "$VM" setvideomodehint "$RES_W" "$RES_H" 32 || true
    sleep 5
    gexec "sh ${GD}/sessio.sh" >/dev/null || die "No s'ha pogut obrir el terminal a l'escriptori."
  else
    groot "sh ${GD}/prepara-servidor.sh ${GUSER}" >/dev/null || die "Ha fallat la preparació del servidor."
  fi
  local limit=$(( $(date +%s) + 120 ))
  until gexec "test -f ${GD}/preparat"; do
    if (( $(date +%s) >= limit )); then
      gexec "journalctl --user -u demo-terminal -n 20 --no-pager 2>/dev/null; sudo journalctl -u demo-terminal -n 20 --no-pager 2>/dev/null" || true
      die "El terminal de la demo no ha arrencat (a dalt, el seu registre)."
    fi
    sleep 2
  done
  sleep 3
}

executa_ordres() {  # retorna el nombre d'ordres que han fallat
  local i=0 errors=0 vel resta desc ordre rc limit
  for linia in "${PASSOS[@]}"; do
    i=$(( i + 1 ))
    vel="${linia%%|*}"; resta="${linia#*|}"; desc="${resta%%|*}"; ordre="${resta#*|}"
    pas "$vel" "${desc}   \$ ${ordre}"
    gexec "echo $i > ${GD}/cua"
    limit=$(( $(date +%s) + 1800 ))
    until gexec "test -f ${GD}/fet.$i"; do
      (( $(date +%s) < limit )) || die "L'ordre $i no acaba: $ordre"
      sleep 2
    done
    rc=$(gexec "cat ${GD}/fet.$i" 2>/dev/null || echo "?")
    if [[ "$rc" == "0" ]]; then ok "[$i] $ordre"
    elif [[ "$rc" == "124" && "$ordre" == timeout\ * ]]; then ok "[$i] $ordre (aturada pel timeout, prevista)"
    else echo "✖ [$i] $ordre → codi $rc"; errors=$(( errors + 1 )); fi
    case "$ordre" in fastfetch) sleep 6 ;; *) sleep 3 ;; esac
  done
  return "$errors"
}

treu_sudo_sense_clau() { gexec "sudo rm -f /etc/sudoers.d/90-demo" || true; }

munta() {
  local rec
  rec=$(find "$OUT" -maxdepth 1 -name 'gravacio*.webm' -size +0 | sort | head -1)
  [[ -n "$rec" ]] || die "No trobo la gravació a $OUT."
  [[ -s "$TSV" ]] || die "No hi ha $TSV."
  info "Muntant el vídeo amb subtítols…"
  python3 -I "${DIR}/eines/munta_video.py" "$OUT" "$rec" "$RES_W" "$RES_H"
}

# ---------- modes ----------
if [[ "$MODE" != "comprova" ]] && ! vbox_respon; then
  die "VirtualBox no respon (servei VBoxSVC). Tanca'l del tot: pkill -f VirtualBoxVM; pkill VBoxSVC; rm -rf /tmp/.vbox-\"\$USER\"-ipc — i torna-ho a provar. Si no n'hi ha prou, reinicia l'ordinador."
fi
case "$MODE" in
  comprova)
    if comprova; then ok "Tot a punt per gravar l'edició $EDICIO."; else die "Arregla el que hi ha marcat amb ✖."; fi
    exit 0 ;;
  esborra)
    VBoxManage showvminfo "$VM" >/dev/null 2>&1 || die "No existeix la màquina $VM."
    read -r -p "S'esborrarà la màquina '$VM' i el seu disc (els ISO es queden). Escriu «sí»: " r
    [[ "$r" == "sí" || "$r" == "si" ]] || die "Cancel·lat."
    VBoxManage controlvm "$VM" poweroff 2>/dev/null || true
    sleep 3
    VBoxManage unregistervm "$VM" --delete
    ok "Màquina $VM esborrada."
    exit 0 ;;
  munta)
    munta; exit 0 ;;
  assaig)
    VBoxManage showvminfo "$VM" >/dev/null 2>&1 || die "No existeix la màquina $VM (instal·la-la primer o fes servir --nom)."
    [[ -f "$PWF" ]] || die "Falta el fitxer de contrasenya $PWF (fes servir --clau)."
    if [[ "$(estat)" != "running" ]]; then
      VBoxManage modifyvm "$VM" --recording=off   # l'assaig no trepitja cap gravació
      VBoxManage startvm "$VM" --type "$START_MODE" >/dev/null
    fi
    info "Assaig a $VM (${EDICIO}): esperant que arrenqui…"
    espera_guestcontrol
    copia_al_convidat
    obre_terminal
    errors=0; executa_ordres || errors=$?
    treu_sudo_sense_clau
    gexec "rm -f ${GD}/clau" || true
    if (( errors == 0 )); then
      ok "Assaig correcte: les ${#PASSOS[@]} ordres han acabat bé. Ja pots gravar."
    else
      die "$errors ordre(s) han fallat. Corregeix $ORDRES i repeteix l'assaig."
    fi
    exit 0 ;;
esac

# ---------- gravar (o continuar) ----------
mkdir -p "$ISO_DIR" "$VMS_DIR" "$OUT"
chmod 700 "$WORK"
if [[ "$MODE" == "grava" ]]; then
  VBoxManage showvminfo "$VM" >/dev/null 2>&1 \
    && die "Ja existeix la màquina '$VM'. Continua amb --continua o esborra-la amb --esborra."
  comprova >/dev/null || die "Falten requisits: executa $0 --comprova --edicio $EDICIO"
  info "VirtualBox $(VBoxManage --version) · edició $EDICIO · Ubuntu $UBU_VER"

  # ISO oficial, verificada amb SHA-256
  SUMS="${ISO_DIR}/SHA256SUMS-${UBU_VER}"
  curl -fsSL --proto '=https' --tlsv1.2 -o "$SUMS" "${UBU_URL}/SHA256SUMS"
  # Es tria pel NOM del fitxer (sort -V sobre la línia sencera ordenaria pel hash!)
  ISO_NAME=$(grep -E " \\*?ubuntu-${UBU_VER/./\\.}(\\.[0-9]+)?-${ISO_TIPUS}-amd64\\.iso\$" "$SUMS" \
    | sed 's/^.*[ *]//' | sort -V | tail -1 || true)
  [[ -n "$ISO_NAME" ]] || die "No trobo la ISO ${ISO_TIPUS} a SHA256SUMS."
  ISO="${ISO_DIR}/${ISO_NAME}"
  verifica() { (cd "$ISO_DIR" && grep -E "[ *]${ISO_NAME//./\\.}\$" "$(basename "$SUMS")" | sha256sum -c --status); }
  if [[ -f "$ISO" ]] && verifica; then
    ok "$ISO_NAME ja descarregada i correcta."
  else
    info "Descarregant $ISO_NAME…"
    curl -fL --proto '=https' --tlsv1.2 -C - -o "$ISO" "${UBU_URL}/${ISO_NAME}"
    verifica || die "La suma SHA-256 de la ISO no coincideix. Esborra-la i torna-hi."
    ok "SHA-256 correcte."
  fi

  # Tipus de sistema: 'unattended detect' pot fallar (NOT_IMPLEMENTED) amb ISOs noves; no passa res.
  OSTYPE=""
  if det=$(VBoxManage unattended detect --iso="$ISO" --machine-readable 2>/dev/null); then
    OSTYPE=$(grep -E '^OSTypeId=' <<<"$det" | cut -d'"' -f2 || true)
  fi
  if [[ -z "$OSTYPE" ]]; then
    OSTYPE=$(VBoxManage list ostypes | sed -n 's/^ID: *//p' | grep -E "^Ubuntu${UBU_VER%%.*}.*_64\$" | head -1 || true)
    [[ -n "$OSTYPE" ]] || OSTYPE="Ubuntu_64"
  fi

  # Contrasenya aleatòria de la màquina, en un fitxer 600 (mai al codi)
  umask 077
  [[ -s "$PWF" ]] || head -c 18 /dev/urandom | base64 | tr -d '/+=\n' > "$PWF"
  chmod 600 "$PWF"

  if [[ "$EDICIO" == "desktop" ]]; then CPUS=4; MEM=8192; DISC=40960; VRAM=128
  else CPUS=2; MEM=4096; DISC=25600; VRAM=64; fi
  info "Creant la màquina $VM…"
  VBoxManage createvm --name "$VM" --ostype "$OSTYPE" --basefolder "$VMS_DIR" --register >/dev/null
  VBoxManage modifyvm "$VM" --cpus="$CPUS" --memory="$MEM" --vram="$VRAM" --graphicscontroller=vmsvga \
    --nic1=nat --clipboard-mode=disabled --drag-and-drop=disabled
  DISK="${VMS_DIR}/${VM}/${VM}.vdi"
  VBoxManage createmedium disk --filename "$DISK" --size "$DISC" --format VDI >/dev/null
  VBoxManage storagectl "$VM" --name SATA --add sata --controller IntelAhci --portcount 2
  VBoxManage storageattach "$VM" --storagectl SATA --port 0 --device 0 --type hdd --medium "$DISK"
  VBoxManage storagectl "$VM" --name IDE --add ide
  rm -f "${OUT}"/gravacio*.webm "$TSV" "${OUT}/t0" "${OUT}/demo.mp4"
  VBoxManage modifyvm "$VM" --recording=on --recording-screens=0 \
    --recording-file="${OUT}/gravacio.webm" --recording-video-res="${RES_W}x${RES_H}" \
    --recording-video-fps=25 --recording-opts=vc_enabled=true,ac_enabled=false

  # shellcheck source=/dev/null
  AMFITRIO=$(. /etc/os-release && echo "${PRETTY_NAME:-Linux}")
  cat > "${OUT}/intro.txt" <<EOF
Ordres executades a l'amfitrió (${AMFITRIO}, VirtualBox $(VBoxManage --version | cut -d r -f1)):

\$ VBoxManage createvm --name ${VM} --ostype ${OSTYPE} --register
\$ VBoxManage modifyvm ${VM} --cpus=${CPUS} --memory=${MEM} --graphicscontroller=vmsvga
\$ VBoxManage createmedium disk --size ${DISC} --format VDI
\$ VBoxManage modifyvm ${VM} --recording=on
\$ VBoxManage unattended install ${VM} \\
      --iso=${ISO_NAME} --install-additions

A partir d'aquí, tot es veu a la pantalla de la màquina.
EOF

  info "Instal·lació desatesa (${START_MODE})…"
  # VirtualBox escriu la contrasenya en clar en aquesta sortida: la filtrem.
  VBoxManage unattended install "$VM" --iso="$ISO" \
    --user="$GUSER" --full-user-name="Demo" --password-file="$PWF" \
    --install-additions --additions-iso="$GA_ISO" \
    --locale="$LOCALE" --country="${LOCALE#*_}" --time-zone=Europe/Madrid \
    --hostname="${VM}.local" --start-vm="$START_MODE" 2>&1 \
    | grep -v -E 'password = ' \
    || die "VirtualBox no ha pogut preparar la instal·lació desatesa de $ISO_NAME. Neteja amb: $0 --esborra"
  T0=$(date +%s); echo "$T0" > "${OUT}/t0"

  pas 1 "Arrenca la ISO d'Ubuntu ${UBU_VER} ${EDICIO^} a la màquina nova."
  sleep 25
  pas 30 "Instal·lació desatesa: VirtualBox respon l'instal·lador i hi afegeix les Guest Additions."
  limit=$(( $(date +%s) + 6300 ))
  until VBoxManage guestproperty get "$VM" /VirtualBox/GuestAdd/Version 2>/dev/null | grep '^Value:' >/dev/null; do
    [[ "$(estat)" == "running" ]] || die "La màquina s'ha aturat durant la instal·lació."
    (( $(date +%s) < limit )) || die "La instal·lació triga més de 105 min. Mira la finestra de la màquina."
    sleep 20
  done
else  # continua
  [[ "$(estat)" == "running" ]] || die "La màquina $VM no està encesa."
  T0=$(cat "${OUT}/t0" 2>/dev/null || true)
  [[ "$T0" =~ ^[1-9][0-9]*$ ]] || die "No trobo ${OUT}/t0."
  [[ -f "$PWF" ]] || die "Falta $PWF"
  sed -i '/\tFIN$/d' "$TSV" 2>/dev/null || true
  info "Continuant amb $VM (gravació iniciada fa $(( ($(date +%s) - T0) / 60 )) min)."
fi

pas 8 "Primera arrencada: Ubuntu acaba de configurar-se."
espera_guestcontrol
pas 8 "Preparació: terminal de la demo i sudo temporal (fora del guió)."
copia_al_convidat
obre_terminal
[[ "$EDICIO" == "desktop" ]] && pas 1 "Escriptori GNOME a punt. Les ordres s'escriuen soles al terminal."
errors=0; executa_ordres || errors=$?

treu_sudo_sense_clau
pas 1 "Fi de la demo: aturada ordenada de la màquina."
sleep 4
groot "rm -f ${GD}/clau; systemctl poweroff" >/dev/null 2>&1 || VBoxManage controlvm "$VM" acpipowerbutton 2>/dev/null || true
limit=$(( $(date +%s) + 180 ))
while [[ "$(estat)" != "poweroff" ]]; do
  if (( $(date +%s) >= limit )); then VBoxManage controlvm "$VM" poweroff 2>/dev/null || true; sleep 3; break; fi
  sleep 3
done
pas 0 "FIN"
sleep 3
munta

echo
ok "Fet. Vídeo: ${OUT}/demo.mp4 (subtítols també a ${OUT}/subtitols.srt)"
(( errors == 0 )) || echo "✖ Atenció: $errors ordre(s) han fallat; es veuen al vídeo. Fes un --assaig abans de tornar a gravar."
info "Entrar a la màquina: usuari '${GUSER}', contrasenya a ${PWF} (permisos 600)."
info "Esborrar la màquina: $0 --esborra --edicio ${EDICIO}"
