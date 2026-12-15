# Annex B · Resolució de problemes

Tots aquests problemes van sortir de debò en preparar aquesta guia (Ubuntu 26.04, VirtualBox 7.2.22).

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `unattended detect`: `NS_ERROR_NOT_IMPLEMENTED … DetectIsoOS()` | La 7.2.22 no reconeix bé la ISO 26.04 | Tria el tipus amb `list ostypes`; la instal·lació funciona igualment |
| La contrasenya surt en clar al terminal | `unattended install` la mostra a «Using values» | Filtra la sortida: `… 2>&1 \| grep -v 'password = '` |
| `guestcontrol` falla 10-20 min després que surti `GuestAdd/Version` | Primera arrencada: cloud-init encara crea l'usuari i reinicia | Bucle d'espera que mostri l'error; després `cloud-init status --wait` |
| `/bin/sh: 0: cannot open sh: No such file` | A la 7.2, després de `--` no va el nom del programa | `--exe=/bin/sh -- -c 'ordre'` |
| `htop` es queda penjat dins `timeout` | `timeout` el treu del primer pla del terminal | `timeout --foreground -s INT 8 htop` |
| `✖ [7] timeout … htop → codi 124` | `timeout` acaba amb 124 quan talla l'ordre, tal com volem | El guió compta com a correcte el 124 de les ordres que comencen per `timeout` |
| `VBoxControl … guestproperty get`: «Could not contact the host system» | Com a usuari normal no té permís | `sudo VBoxControl …` |
| `--comprova` diu que falta un filtre d'ffmpeg que sí que hi és | `grep -q` + `pipefail` → SIGPIPE | `grep … >/dev/null` en lloc de `grep -q` |
| Error vermell `VBOX_E_INVALID_OBJECT_STATE` en apagar | Consultar l'estat just mentre s'apaga | Inofensiu; el guió amaga aquest error |
| L'Extension Pack surt `Usable: false` | VirtualBox s'ha actualitzat i el pack no | Reinstal·la'l de la mateixa versió o desinstal·la'l |
| Vídeo massa llarg (18 min) | Esperes llargues a velocitat real | `munta_video.py` limita cada tram a 20 s; torna a muntar amb `--munta` |
| La ruta de la ISO de les Guest Additions no existeix | Ruta donada de memòria | `dpkg -L virtualbox-7.2 \| grep -i additions` |
| «Oracle VirtualBox is not responding», finestra negra amb `[Starting]` | La interfície gràfica de VirtualBox es bloqueja (sovint amb el gestor obert de fa estona o amb KVM carregat); la màquina pot estar funcionant per sota | Prem **Wait**, no **Force Quit**. Comprova-ho sense VirtualBox: `ls -l` del `.vdi` (ha de créixer) i el final de `Logs/VBox.log`. No gravis amb `--headless` (el vídeo surt negre, vegeu la fila següent): descarrega KVM, tanca el gestor de VirtualBox i torna-ho a provar amb finestra |
| El vídeo surt **tot negre** | Amb `--type headless` i VMSVGA, VirtualBox 7.2.22 no grava cap fotograma (12 kB en 2 min; amb finestra, 9 MB) | Grava amb finestra. El guió ara s'atura si demanes `--headless` en gravar; `--headless` només serveix per a `--assaig` |
| `VBoxManage list runningvms` es queda encallat | El servei VBoxSVC està bloquejat | Ctrl+C; fes servir `timeout 15 VBoxManage …` per vigilar la màquina |
| `Failed to create the VirtualBox object!` · `NS_ERROR_FAILURE` · «the VirtualBox COM server is not running» | Han quedat processos de VirtualBox o el canal IPC a `/tmp` després de matar-los a mà | `pkill -9 -f VirtualBoxVM; pkill -9 VBoxSVC; pkill -9 VBoxXPCOMIPCD; rm -rf /tmp/.vbox-"$USER"-ipc` i `timeout 30 VBoxManage list vms`. Si no, reinicia. El guió ara ho detecta i s'atura amb aquest missatge |
| `--esborra` diu «No existeix la màquina» però la carpeta hi és | VBoxSVC no responia (vegeu la fila anterior) | Arregla VBoxSVC i torna a fer `--esborra` |
| La màquina no arrenca o la finestra es penja amb `kvm_intel` carregat | KVM i VirtualBox es disputen VT-x | `sudo modprobe -r kvm_intel kvm` (o `kvm_amd`) abans de començar; `--comprova` avisa si KVM està carregat |
| `showvminfo`: `Unknown option: --machine-readable` | Cada subordre l'escriu diferent | `showvminfo … --machinereadable`; en canvi, `unattended detect … --machine-readable` |
| La demo server va fer servir la ISO 26.04 i no la 26.04.1 | `sort -V` sobre la línia sencera del `SHA256SUMS` ordena pel hash, no pel nom | Ordenar només el nom del fitxer (`sed 's/^.*[ *]//' \| sort -V`); corregit al guió |

**Vigilar la màquina sense dependre de la finestra de VirtualBox** (en un altre terminal):

```bash
watch -n 30 '
timeout 15 VBoxManage showvminfo demo-escriptori --machinereadable | grep ^VMState=
timeout 15 VBoxManage guestproperty get demo-escriptori /VirtualBox/GuestAdd/Version
ls -sh ~/demo-vbox/vms/demo-escriptori/demo-escriptori.vdi ~/demo-vbox/sortida-demo-escriptori/gravacio*.webm'
timeout 15 VBoxManage controlvm demo-escriptori screenshotpng /tmp/demo.png && xdg-open /tmp/demo.png
```
