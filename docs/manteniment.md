# 7 · Mantenir al dia VirtualBox i les extensions

VirtualBox té **tres peces** que s'han d'actualitzar juntes. Si una es queda enrere, o deixa de funcionar
o deixa forats de seguretat oberts:

| Peça | On viu | Com s'actualitza |
| --- | --- | --- |
| **VirtualBox** | Amfitrió (paquet `virtualbox-7.2`) | `apt`, des del repositori d'Oracle |
| **Extension Pack** (opcional) | Amfitrió | A mà: **apt no el toca** |
| **Guest Additions** | Dins de cada màquina | Des de l'amfitrió (`guestcontrol updatega`) o des de dins |

## Cada quan surt una versió

Dates de la branca 7.2 segons el registre de canvis del manual oficial:

| Versió | Data | | Versió | Data |
| --- | --- | --- | --- | --- |
| 7.2.24 | 15/12/2026 | | 7.2.12 | 30/06/2026 |
| 7.2.22 | 20/10/2026 | | 7.2.10 | 16/06/2026 |
| 7.2.20 | 22/09/2026 | | 7.2.8 | 21/04/2026 |
| 7.2.18 | 15/09/2026 | | 7.2.6 | 20/01/2026 |
| 7.2.16 | 18/08/2026 | | 7.2.4 | 21/10/2025 |
| 7.2.14 | 21/07/2026 | | 7.2.0 | 14/08/2025 |

Surt **gairebé cada mes**, i les versions que coincideixen amb l'actualització trimestral d'Oracle
(gener, abril, juliol, octubre) solen portar correccions de seguretat. La 7.2.24 només conté això:
*Security-related fixes*. Oracle no publica quins CVE arregla fins més tard, així que la norma és senzilla:
**actualitza sempre a l'última 7.2**.

!!! warning "Branca sense suport"
    La 7.1 ja no rep correccions. Si un equip encara la té, passa'l a la 7.2.

## Rutina mensual (10 minuts)

```bash
cd VirtualBox-Segur/exemples/manteniment
sudo apt update
./estat-virtualbox.sh            # només llegeix: diu què cal fer
```

`estat-virtualbox.sh` comprova les tres peces i acaba amb ✔ si tot és al dia:

```text
✔ VirtualBox 7.2.24 (paquet virtualbox-7.2, al dia segons apt)
✔ Extension Pack 7.2.24 (coincideix i és utilitzable)
✔ demo-escriptori (poweroff): Guest Additions 7.2.24
✖ demo-server (poweroff): Guest Additions 7.2.22, més antigues que 7.2.24 → …
```

### 1. VirtualBox

```bash
VBoxManage list runningvms                 # ha de sortir buit
sudo apt update && sudo apt upgrade        # porta la nova virtualbox-7.2
VBoxManage --version
```

!!! danger "Apaga les màquines abans"
    Actualitzar amb màquines enceses (o en estat desat) les pot deixar penjades. Apaga-les del tot
    (`VBoxManage controlvm NOM acpipowerbutton`), no les «desis».

El paquet recompila sol els mòduls del nucli (`vboxdrv`). Si després d'actualitzar el nucli o VirtualBox
les màquines no arrenquen, torna'ls a compilar amb `sudo /sbin/vboxconfig`.

!!! note "Per què no automàticament"
    `unattended-upgrades` d'Ubuntu, per defecte, només instal·la les actualitzacions de seguretat dels
    repositoris d'Ubuntu, no les del d'Oracle. És millor així: una actualització amb màquines enceses
    les pot trencar. Fes-ho a mà, un cop al mes, amb les màquines apagades.

### 2. Extension Pack

Després de cada actualització de VirtualBox, l'Extension Pack queda amb la versió antiga i surt
`Usable: false`. Dues opcions:

```bash
./actualitza-extpack.sh          # baixa el de la mateixa versió, comprova el SHA-256 i l'instal·la
./actualitza-extpack.sh --treu   # o el treus, si no fas servir Oracle Cloud ni PXE
```

El guió baixa el fitxer i el `SHA256SUMS` de `https://download.virtualbox.org/virtualbox/<versió>/`,
compara la suma i només llavors executa `sudo VBoxManage extpack install --replace`. VBoxManage mostra la
llicència (PUEL) i n'has d'acceptar el text: llegeix-lo, té condicions diferents de les de VirtualBox.

### 3. Guest Additions

Les màquines ja instal·lades continuen funcionant amb unes Guest Additions més antigues, però és millor
posar-les al dia. Amb la màquina encesa i la sessió de les Guest Additions activa:

```bash
VBoxManage guestcontrol NOM updatega --username=demo --passwordfile=FITXER \
  --wait-ready --verify --reboot
```

Si `updatega` falla (depèn de la distribució del convidat), fes-ho des de dins: posa la ISO de
`/usr/share/virtualbox/VBoxGuestAdditions.iso` a la unitat de la màquina i executa
`sudo sh /media/$USER/VBox_GAs_*/VBoxLinuxAdditions.run`.

!!! tip "Màquines d'un sol ús"
    Per a les demos d'aquest repositori no cal: s'esborren i es tornen a crear, i la instal·lació desatesa
    ja hi posa les Guest Additions de la versió de l'amfitrió.

## Què hem provat

| Pas | Estat |
| --- | --- |
| `apt upgrade` de 7.2.22 a 7.2.24 (Ubuntu 26.04) | ✔ Provat |
| Extension Pack 7.2.24 instal·lat | ✔ Provat (confirma `Usable: true` amb `VBoxManage list extpacks`) |
| `estat-virtualbox.sh` i `actualitza-extpack.sh` | ShellCheck net; pendent de provar en un equip real |
| `guestcontrol updatega` en un convidat Ubuntu 26.04 | No provat |
