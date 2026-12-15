# 1 · Instal·lació segura de VirtualBox 7.2

## Quina versió

| Peça | Versió (desembre de 2026) | Notes |
| --- | --- | --- |
| VirtualBox | **7.2.24** (15/12/2026, correccions de seguretat) | Branca 7.2 amb suport; la 7.1 ja no en té. Guia provada amb la 7.2.22 |
| Ubuntu (amfitrió i convidat) | **26.04.1 LTS** | Suport estàndard fins al 2031 |
| Extension Pack | La mateixa que VirtualBox | Opcional; llicència PUEL a part |

!!! warning "No barregis paquets"
    Ubuntu també té un paquet `virtualbox` (més antic). Instal·la **només** el d'Oracle (`virtualbox-7.2`)
    o només el d'Ubuntu, mai els dos: entren en conflicte.

## Repositori d'Oracle amb la clau verificada

```bash
# 1. Baixa la clau i comprova'n l'empremta ABANS de fer-la servir
curl -fsSL --proto '=https' -o /tmp/oracle_vbox_2016.asc https://www.virtualbox.org/download/oracle_vbox_2016.asc
gpg --show-keys --with-fingerprint /tmp/oracle_vbox_2016.asc
#   Ha de sortir: B9F8 D658 297A F3EF C18D  5CDF A2F6 83C5 2980 AECF

# 2. Desa-la en un anell propi (només val per a aquest repositori)
sudo gpg --dearmor -o /usr/share/keyrings/oracle-virtualbox-2016.gpg /tmp/oracle_vbox_2016.asc

# 3. Afegeix el repositori, limitat a aquesta clau
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/oracle-virtualbox-2016.gpg] https://download.virtualbox.org/virtualbox/debian resolute contrib" \
  | sudo tee /etc/apt/sources.list.d/virtualbox.list

# 4. Instal·la
sudo apt update && sudo apt install virtualbox-7.2
```

Comprova què tens i d'on ve:

```bash
VBoxManage --version                       # p. ex. 7.2.24r175303 (sense «_Ubuntu»: és la d'Oracle)
apt-cache policy virtualbox-7.2            # «Installed» i «Candidate» han de coincidir
cat /etc/apt/sources.list.d/virtualbox.list   # ha de portar signed-by=
```

A partir d'aquí, les actualitzacions arriben amb `sudo apt update && sudo apt upgrade`.

## Extension Pack: millor sense

```bash
VBoxManage list extpacks
```

- No s'actualitza amb apt: cada vegada que VirtualBox s'actualitza, l'Extension Pack queda amb una
  versió diferent i deixa de funcionar (`Usable: false`) fins que el tornes a instal·lar.
- A la 7.2 només hi ha la integració amb Oracle Cloud i la ROM d'arrencada per xarxa (PXE).
- Té una llicència pròpia (PUEL), diferent de la de VirtualBox.

Si el necessites, instal·la'l **verificat** i de la mateixa versió (exemple per a la 7.2.24):

```bash
V=7.2.24; cd "$(mktemp -d)"
curl -fLO --proto '=https' "https://download.virtualbox.org/virtualbox/$V/SHA256SUMS"
curl -fLO --proto '=https' "https://download.virtualbox.org/virtualbox/$V/Oracle_VirtualBox_Extension_Pack-$V.vbox-extpack"
sha256sum -c --ignore-missing SHA256SUMS          # ha de dir: OK
sudo VBoxManage extpack install --replace "Oracle_VirtualBox_Extension_Pack-$V.vbox-extpack"
```

Si no fas servir ni Oracle Cloud ni PXE, desinstal·la'l (es pot tornar a posar quan vulguis):

```bash
sudo VBoxManage extpack uninstall "Oracle VirtualBox Extension Pack"
```

## On és cada cosa

| Què | On |
| --- | --- |
| ISO de les Guest Additions de la teva versió | `/usr/share/virtualbox/VBoxGuestAdditions.iso` |
| Plantilles de la instal·lació desatesa | `/usr/share/virtualbox/UnattendedTemplates/` |
| Màquines (per defecte) | `~/VirtualBox VMs/` |

!!! tip "No endevinis rutes"
    `dpkg -L virtualbox-7.2 | grep -i additions` diu on és exactament cada fitxer del paquet.
