# Annex B · Resolució de problemes

Tots aquests problemes van sortir de debò en preparar aquesta guia (Ubuntu 26.04, VirtualBox 7.2.22).

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `unattended detect`: `NS_ERROR_NOT_IMPLEMENTED … DetectIsoOS()` | La 7.2.22 no reconeix bé la ISO 26.04 | Tria el tipus amb `list ostypes`; la instal·lació funciona igualment |
| La contrasenya surt en clar al terminal | `unattended install` la mostra a «Using values» | Filtra la sortida: `… 2>&1 \| grep -v 'password = '` |
| `guestcontrol` falla 10-20 min després que surti `GuestAdd/Version` | Primera arrencada: cloud-init encara crea l'usuari i reinicia | Bucle d'espera que mostri l'error; després `cloud-init status --wait` |
| `/bin/sh: 0: cannot open sh: No such file` | A la 7.2, després de `--` no va el nom del programa | `--exe=/bin/sh -- -c 'ordre'` |
| `htop` es queda penjat dins `timeout` | `timeout` el treu del primer pla del terminal | `timeout --foreground -s INT 8 htop` |
| `VBoxControl … guestproperty get`: «Could not contact the host system» | Com a usuari normal no té permís | `sudo VBoxControl …` |
| `--comprova` diu que falta un filtre d'ffmpeg que sí que hi és | `grep -q` + `pipefail` → SIGPIPE | `grep … >/dev/null` en lloc de `grep -q` |
| Error vermell `VBOX_E_INVALID_OBJECT_STATE` en apagar | Consultar l'estat just mentre s'apaga | Inofensiu; el guió amaga aquest error |
| L'Extension Pack surt `Usable: false` | VirtualBox s'ha actualitzat i el pack no | Reinstal·la'l de la mateixa versió o desinstal·la'l |
| Vídeo massa llarg (18 min) | Esperes llargues a velocitat real | `munta_video.py` limita cada tram a 20 s; torna a muntar amb `--munta` |
| La ruta de la ISO de les Guest Additions no existeix | Ruta donada de memòria | `dpkg -L virtualbox-7.2 \| grep -i additions` |
