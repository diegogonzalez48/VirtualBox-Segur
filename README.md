# VirtualBox segur

**🌐 Web: <https://diegogonzalez48.github.io/VirtualBox-Segur/>**

Guia pràctica per fer servir **VirtualBox 7.2** des de la **línia d'ordres** i pensant en la
**ciberseguretat**, amb **Ubuntu 26.04 LTS**. CFGS ASIX, perfil professional en ciberseguretat
(material de suport per a 0374, 0378, C037 i C038).

| Part | Contingut |
| --- | --- |
| [Comença aquí](docs/installacio.md) | Instal·lació segura de VirtualBox 7.2, VBoxManage, instal·lació desatesa d'Ubuntu |
| [Aprèn a fons](docs/guestcontrol.md) | guestcontrol, gravació i vídeo amb subtítols, seguretat, [mantenir-ho al dia](docs/manteniment.md) |
| [Lab](docs/laboratoris/demo-gravada.md) | Demo gravada i subtitulada d'Ubuntu 26.04 Server i Desktop |
| [Annexos](docs/annexos/xuleta.md) | Xuleta d'ordres i resolució de problemes |

## Exemple: demo gravada

[`exemples/demo-gravada/`](exemples/demo-gravada/) crea una màquina, hi instal·la Ubuntu 26.04 sense
tocar res, hi tecleja i executa ordres en un terminal visible i en munta un vídeo amb subtítols.

```bash
git clone https://github.com/diegogonzalez48/VirtualBox-Segur.git
cd VirtualBox-Segur/exemples/demo-gravada
./demo-vbox.sh --comprova --edicio desktop     # requisits
./demo-vbox.sh --edicio desktop                # grava (45-75 min)
```

| Fitxer | Què és |
| --- | --- |
| `demo-vbox.sh` | Guió principal (modes `--comprova`, `--assaig`, `--continua`, `--munta`, `--esborra`) |
| `ordres-server.txt`, `ordres-desktop.txt` | Les ordres que es veuen al vídeo, amb la seva explicació |
| `guest/` | El que s'executa dins la màquina: terminal de la demo i preparació |
| `eines/munta_video.py` | Munta el vídeo i els subtítols amb ffmpeg (només biblioteca estàndard) |

**Provat a:** Ubuntu 26.04.1 LTS + GNOME 50 + VirtualBox 7.2.24 (15/12/2026): les dues demos (Desktop
i Server 26.04.1) gravades **sense cap error a la primera**, 2,6 i 2,1 min de vídeo. Abans, amb la 7.2.22. **No provat:** altres distribucions amfitriones, VirtualBox anteriors a la 7.2 i convidats que no
siguin Ubuntu.

## Web

El web es genera amb [Zensical](https://zensical.org/) (successor de Material for MkDocs, que llegeix el
mateix `mkdocs.yml`) i es publica a GitHub Pages automàticament amb cada `push` a `main`.

Per activar-ho la primera vegada: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

## Treballar en local

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve          # http://127.0.0.1:8000
```

Les pàgines són fitxers Markdown a `docs/`; el menú es defineix a `mkdocs.yml`.

## Manteniment

Aquest repositori comparteix la plantilla de manteniment amb Vagrant-Segur, MP07, MP08, MP14, C037, C038,
0374, 0371 i 0378.

| Component | Versió fixada | Fi de suport |
| --- | --- | --- |
| VirtualBox (contingut) | 7.2.24 (provat amb 7.2.22) | Branca 7.2 amb suport; sense data de fi publicada |
| Ubuntu (contingut) | 26.04.1 LTS | Suport estàndard fins al 2031 |
| Zensical (generador) | 0.1.8 (beta, MIT) | sense data; manté `mkdocs.yml` |
| Python (CI) | 3.14 | 31/10/2030 |
| Runner de GitHub Actions | `ubuntu-26.04` | 29/05/2031 |
| Actions (checkout, setup-python, pages) | fixades per SHA | Node 24: 30/04/2028 |

**Contingut que caduca** (revisar cada setembre i cada actualització trimestral d'Oracle, gener/abril/juliol/octubre):
versió de VirtualBox, si `unattended detect` ja reconeix la ISO, la llista d'ordres de la demo.

**Automàtic**

- Dependabot obre cada dilluns una PR agrupada si hi ha versions noves (amb 7 dies d'espera).
- El workflow *Auditoria de seguretat* passa `pip-audit`, **ShellCheck** als guions i revisa els enllaços externs.
- Cal tenir actives les alertes de Dependabot i el *secret scanning* amb *push protection* a *Settings → Advanced Security*.

**Seguretat del repositori**: el `.gitignore` exclou ISOs, discos, gravacions, vídeos i fitxers `clau-*`.
Les contrasenyes de les màquines no han d'arribar mai a Git.

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
