# 3 · Instal·lació desatesa d'Ubuntu

`VBoxManage unattended install` prepara una instal·lació automàtica: VirtualBox genera la configuració
de l'instal·lador d'Ubuntu (*autoinstall*), crea l'usuari, posa l'idioma i la zona horària i, si ho demanes,
instal·la les **Guest Additions** de la mateixa versió que el teu VirtualBox.

## 1. ISO oficial, verificada

```bash
cd ~/iso
curl -fLO --proto '=https' https://releases.ubuntu.com/26.04/SHA256SUMS
curl -fLO --proto '=https' https://releases.ubuntu.com/26.04/ubuntu-26.04.1-live-server-amd64.iso
sha256sum -c --ignore-missing SHA256SUMS          # ha de dir: OK
```

## 2. Contrasenya fora del codi

```bash
umask 077
head -c 18 /dev/urandom | base64 | tr -d '/+=\n' > ~/clau-prova     # fitxer 600
```

## 3. Instal·lació

```bash
VBoxManage unattended install prova --iso="$HOME/iso/ubuntu-26.04.1-live-server-amd64.iso" \
  --user=demo --full-user-name="Demo" --password-file="$HOME/clau-prova" \
  --install-additions --additions-iso=/usr/share/virtualbox/VBoxGuestAdditions.iso \
  --locale=es_ES --country=ES --time-zone=Europe/Madrid \
  --hostname=prova.local --start-vm=gui 2>&1 | grep -v 'password = '
```

!!! danger "VirtualBox escriu la contrasenya en clar"
    La sortida d'`unattended install` inclou `password = …`. Filtra-la (com a dalt) perquè no quedi al
    terminal, a l'historial ni en una captura.

## 4. Saber quan ha acabat

Quan les Guest Additions funcionen, VirtualBox ho publica com a propietat del convidat:

```bash
VBoxManage guestproperty get prova /VirtualBox/GuestAdd/Version    # Value: 7.2.22
```

Però **encara no està llest**: a la primera arrencada, cloud-init crea l'usuari i les claus SSH i pot
reiniciar. Espera que `guestcontrol` respongui (capítol 4) i després `cloud-init status --wait`.

## Què hem comprovat (Ubuntu 26.04 amfitrió, VirtualBox 7.2.22 i 7.2.24)

| Convidat | Resultat |
| --- | --- |
| Ubuntu 26.04.1 Server (i la 26.04 d'abril) | ✔ S'instal·la sol amb les Guest Additions 7.2.22 i 7.2.24 |
| Ubuntu 26.04.1 Desktop | ✔ S'instal·la sol amb les Guest Additions 7.2.22 i 7.2.24 |
| `unattended detect` amb la ISO 26.04 | ✖ `NS_ERROR_NOT_IMPLEMENTED`; no impedeix la instal·lació |

Si `detect` falla, tria el tipus de sistema tu mateix (`VBoxManage list ostypes`).
